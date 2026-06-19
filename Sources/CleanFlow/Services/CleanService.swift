import Foundation

/// Moves selected files into quarantine (never a direct delete) and records the
/// resulting job. Streams progress so the UI shows a real bar.
actor CleanService {
    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
    }

    /// Quarantine every file in the given categories. The terminal event carries
    /// the persisted `CleanJob`.
    func clean(categories: [ScanCategory], summary: String) -> AsyncThrowingStream<CleanProgress, Error> {
        AsyncThrowingStream { continuation in
            let storage = self.storage
            let task = Task {
                do {
                    let files = categories.flatMap(\.items)
                    let bytes = files.reduce(Int64(0)) { $0 + $1.size }
                    let jobID = UUID()

                    if files.isEmpty {
                        let empty = CleanJob(id: jobID, date: Date(), summary: summary, bytesFreed: 0, itemCount: 0)
                        continuation.yield(CleanProgress(fraction: 1, currentName: nil, job: empty))
                        continuation.finish()
                        return
                    }

                    for (index, file) in files.enumerated() {
                        try Task.checkCancellation()
                        try await Task.sleep(for: .milliseconds(70))
                        await storage.quarantine(file, jobID: jobID)
                        let fraction = Double(index + 1) / Double(files.count)
                        continuation.yield(CleanProgress(fraction: fraction, currentName: file.name, job: nil))
                    }

                    let job = CleanJob(
                        id: jobID,
                        date: Date(),
                        summary: summary,
                        bytesFreed: bytes,
                        itemCount: files.count,
                        status: .completed,
                        items: files
                    )
                    await storage.record(job: job)
                    continuation.yield(CleanProgress(fraction: 1, currentName: nil, job: job))
                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish(throwing: CancellationError())
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
