import SwiftUI
import Observation

@MainActor
@Observable
final class ScanViewModel {
    private let services: AppServices

    var phase: ScanPhase = .idle
    var fraction: Double = 0
    var currentPath: String?
    var categories: [ScanCategory] = []
    var result: ScanResult?
    var lastJob: CleanJob?
    var errorMessage: String?

    private var scanTask: Task<Void, Never>?
    private var cleanTask: Task<Void, Never>?

    init(services: AppServices) {
        self.services = services
    }

    // MARK: Derived

    var selectedCategories: [ScanCategory] { categories.filter(\.isSelected) }

    var selectedBytes: Int64 {
        selectedCategories.reduce(0) { $0 + $1.reclaimable }
    }

    var selectedCount: Int {
        selectedCategories.reduce(0) { $0 + $1.count }
    }

    var canClean: Bool { phase == .preview && selectedCount > 0 }

    // MARK: Scan

    func startScan() {
        guard !phase.isBusy else { return }
        errorMessage = nil
        result = nil
        categories = []
        fraction = 0
        currentPath = nil

        scanTask?.cancel()
        scanTask = Task { [weak self] in
            guard let self else { return }
            do {
                for try await progress in await services.scan.scan() {
                    self.phase = progress.phase
                    self.fraction = progress.fraction
                    if let path = progress.scannedPath { self.currentPath = path }
                    if let result = progress.result {
                        self.result = result
                        self.categories = result.categories
                        await self.services.storage.setLastScan(result)
                    }
                }
            } catch is CancellationError {
                self.resetToIdle()
            } catch {
                self.errorMessage = error.localizedDescription
                self.resetToIdle()
            }
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        scanTask = nil
        resetToIdle()
    }

    // MARK: Selection

    func toggle(_ category: ScanCategory) {
        guard let idx = categories.firstIndex(where: { $0.id == category.id }) else { return }
        categories[idx].isSelected.toggle()
    }

    func setAllSelected(_ value: Bool) {
        for idx in categories.indices { categories[idx].isSelected = value }
    }

    // MARK: Clean

    func confirmClean() {
        guard canClean else { return }
        let chosen = selectedCategories
        let summary = "Smart Clean • \(chosen.count) categories"
        phase = .confirming

        cleanTask?.cancel()
        cleanTask = Task { [weak self] in
            guard let self else { return }
            do {
                self.phase = .cleaning
                self.fraction = 0
                for try await progress in await services.clean.clean(categories: chosen, summary: summary) {
                    self.fraction = progress.fraction
                    self.currentPath = progress.currentName
                    if let job = progress.job {
                        self.lastJob = job
                    }
                }
                self.phase = .completed
            } catch is CancellationError {
                self.phase = .preview
            } catch {
                self.errorMessage = error.localizedDescription
                self.phase = .preview
            }
        }
    }

    func cancelClean() {
        cleanTask?.cancel()
        cleanTask = nil
        phase = .preview
    }

    /// Undo the just-completed clean by restoring its job from quarantine.
    func undoLastClean() async {
        guard let job = lastJob else { return }
        await services.storage.restore(jobID: job.id)
        lastJob = nil
        resetToIdle()
    }

    func reset() {
        resetToIdle()
    }

    private func resetToIdle() {
        phase = .idle
        fraction = 0
        currentPath = nil
    }
}
