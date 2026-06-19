import Foundation

/// Owns the durable application state: the last scan result, quarantine, and the
/// clean history. In-memory for this reference build; the shape matches what a
/// disk-backed (e.g. SwiftData) store would expose. Actor-isolated for safety.
actor StorageService {
    private var lastScan: ScanResult?
    private var quarantineItems: [QuarantineItem] = []
    private var history: [CleanJob]

    init() {
        // Seed with sample data so the app feels alive on first launch.
        self.lastScan = MockData.sampleResult()
        self.history = MockData.sampleJobs()
    }

    // MARK: Scan result

    func lastScanResult() -> ScanResult? { lastScan }

    func setLastScan(_ result: ScanResult) { lastScan = result }

    // MARK: Quarantine

    func quarantine(_ file: FileItem, jobID: UUID) {
        quarantineItems.append(QuarantineItem(file: file, quarantinedAt: Date(), jobID: jobID))
    }

    func quarantine() -> [QuarantineItem] {
        quarantineItems.sorted { $0.quarantinedAt > $1.quarantinedAt }
    }

    func quarantineTotalBytes() -> Int64 {
        quarantineItems.reduce(0) { $0 + $1.file.size }
    }

    /// Permanently remove a quarantined item (the only place a real delete would
    /// happen — here it just drops the record).
    func purge(_ id: QuarantineItem.ID) {
        quarantineItems.removeAll { $0.id == id }
    }

    func purgeAll() {
        quarantineItems.removeAll()
    }

    // MARK: History

    func record(job: CleanJob) {
        history.insert(job, at: 0)
    }

    func jobs() -> [CleanJob] {
        history.sorted { $0.date > $1.date }
    }

    /// Restore a job: pull its items out of quarantine and flip its status.
    func restore(jobID: UUID) {
        quarantineItems.removeAll { $0.jobID == jobID }
        if let idx = history.firstIndex(where: { $0.id == jobID }) {
            history[idx].status = .restored
        }
    }
}
