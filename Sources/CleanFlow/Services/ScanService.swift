import Foundation

/// Performs a REAL, read-only scan of safe user-domain locations using
/// `FileManager`, computing actual allocated sizes. It never deletes or moves
/// anything — discovery only. Results feed the preview; the (separate)
/// `CleanService` decides what happens next.
///
/// Runs off the main actor and streams real progress. Cancellation is honoured
/// cooperatively — cancelling the consuming task tears the stream down.
actor ScanService {

    // MARK: Configuration

    /// One child URL queued for sizing, tagged with its category index.
    private struct WorkItem: Sendable {
        let groupIndex: Int
        let url: URL
    }

    /// A logical category mapped to one or more real roots on disk.
    private struct Group: Sendable {
        let name: String
        let detail: String
        let symbol: String
        let tint: Tint
        let kind: FileKind
        let inferKind: Bool          // derive kind from each file's extension
        let safe: Bool               // default safety flag for produced items
        let selected: Bool           // selected by default in the preview
        let roots: [URL]
        let olderThanDays: Int?      // only include children older than N days
    }

    /// `nonisolated` immutable so the concurrent size-computation helpers can read
    /// it without hopping back onto the actor.
    private nonisolated let home = FileManager.default.homeDirectoryForCurrentUser

    private nonisolated func makeGroups() -> [Group] {
        let lib = home.appending(path: "Library")
        let dev = lib.appending(path: "Developer")
        return [
            Group(name: "System Caches", detail: "Rebuildable application caches",
                  symbol: "shippingbox", tint: .orange, kind: .cache,
                  inferKind: false, safe: true, selected: true,
                  roots: [lib.appending(path: "Caches")], olderThanDays: nil),

            Group(name: "Application Logs", detail: "Diagnostic & crash logs",
                  symbol: "doc.text", tint: .yellow, kind: .log,
                  inferKind: false, safe: true, selected: true,
                  roots: [lib.appending(path: "Logs")], olderThanDays: nil),

            Group(name: "Developer Junk", detail: "Xcode derived data, archives & simulators",
                  symbol: "hammer", tint: .green, kind: .developer,
                  inferKind: false, safe: true, selected: true,
                  roots: [
                    dev.appending(path: "Xcode/DerivedData"),
                    dev.appending(path: "Xcode/Archives"),
                    dev.appending(path: "Xcode/iOS DeviceSupport"),
                    dev.appending(path: "CoreSimulator/Caches")
                  ], olderThanDays: nil),

            Group(name: "Downloads Clutter", detail: "Files untouched for 30+ days",
                  symbol: "archivebox", tint: .gray, kind: .archive,
                  inferKind: true, safe: false, selected: false,
                  roots: [home.appending(path: "Downloads")], olderThanDays: 30),

            Group(name: "Trash", detail: "Items waiting to be emptied",
                  symbol: "trash", tint: .red, kind: .other,
                  inferKind: true, safe: true, selected: true,
                  roots: [home.appending(path: ".Trash")], olderThanDays: nil)
        ]
    }

    // MARK: Public API

    func scan() -> AsyncThrowingStream<ScanProgress, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let result = try await self.performScan(continuation: continuation)
                    continuation.yield(ScanProgress(phase: .preview, fraction: 1, result: result))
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

    // MARK: Scan implementation

    private nonisolated func performScan(
        continuation: AsyncThrowingStream<ScanProgress, Error>.Continuation
    ) async throws -> ScanResult {
        let groups = makeGroups()

        // Phase 1 — enumerate immediate children of every root (cheap, one level).
        // Immutable so it can be safely captured by the concurrent sizing tasks.
        let work: [WorkItem] = groups.enumerated().flatMap { index, group in
            group.roots.flatMap { root in
                children(of: root, olderThanDays: group.olderThanDays).map { WorkItem(groupIndex: index, url: $0) }
            }
        }

        guard !work.isEmpty else {
            return ScanResult(categories: [], scannedAt: Date(), filesScanned: 0)
        }

        // Phase 2 — compute real sizes CONCURRENTLY. A single root like
        // ~/Library/Caches can hold 1M+ files; sizing children in parallel keeps
        // the scan responsive and progress flowing as each child completes.
        var bucket: [[FileItem]] = Array(repeating: [], count: groups.count)
        var filesScanned = 0
        let total = work.count
        var processed = 0
        let maxConcurrent = max(2, min(8, ProcessInfo.processInfo.activeProcessorCount))

        try await withThrowingTaskGroup(of: (Int, FileItem?).self) { taskGroup in
            var next = 0
            // Prime the group up to the concurrency window.
            while next < min(maxConcurrent, total) {
                let index = next
                taskGroup.addTask { [self] in try submit(work[index], groups: groups) }
                next += 1
            }
            // Drain + refill: as each child finishes, yield progress and queue another.
            while let (groupIndex, file) = try await taskGroup.next() {
                processed += 1
                if let file {
                    bucket[groupIndex].append(file)
                    filesScanned += 1
                }
                continuation.yield(ScanProgress(
                    phase: .scanning,
                    fraction: Double(processed) / Double(total),
                    scannedPath: file?.path
                ))
                if next < total {
                    let index = next
                    taskGroup.addTask { [self] in try submit(work[index], groups: groups) }
                    next += 1
                }
            }
        }

        // Phase 3 — categorize (build the result for review).
        let categorizeSteps = 6
        for step in 0...categorizeSteps {
            try Task.checkCancellation()
            try await Task.sleep(for: .milliseconds(30))
            continuation.yield(ScanProgress(phase: .categorizing, fraction: Double(step) / Double(categorizeSteps)))
        }

        var categories: [ScanCategory] = []
        for (index, group) in groups.enumerated() {
            let items = bucket[index].sorted { $0.size > $1.size }
            guard !items.isEmpty else { continue }
            categories.append(ScanCategory(
                name: group.name,
                detail: group.detail,
                symbol: group.symbol,
                tint: group.tint,
                items: items,
                isSelected: group.selected
            ))
        }

        return ScanResult(
            categories: categories.sorted { $0.reclaimable > $1.reclaimable },
            scannedAt: Date(),
            filesScanned: filesScanned
        )
    }

    // MARK: File-system helpers (nonisolated — run concurrently off the actor)

    /// Size one work item into a `FileItem`. Runs on the global executor so many
    /// children can be measured in parallel.
    private nonisolated func submit(_ item: WorkItem, groups: [Group]) throws -> (Int, FileItem?) {
        let group = groups[item.groupIndex]
        let file = try makeFileItem(at: item.url, category: group.kind,
                                    inferKind: group.inferKind, safe: group.safe)
        return (item.groupIndex, file)
    }

    /// Immediate children of a directory, optionally filtered to "older than N days".
    private nonisolated func children(of root: URL, olderThanDays days: Int?) -> [URL] {
        let keys: [URLResourceKey] = [.contentModificationDateKey]
        guard let items = try? FileManager.default.contentsOfDirectory(
            at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]
        ) else { return [] }

        guard let days else { return items }
        let cutoff = Date(timeIntervalSinceNow: -Double(days) * 86_400)
        return items.filter { url in
            let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date()
            return modified < cutoff
        }
    }

    /// Build a `FileItem` for a child, computing its real (recursive) size.
    private nonisolated func makeFileItem(at url: URL, category kind: FileKind, inferKind: Bool, safe: Bool) throws -> FileItem? {
        let keys: Set<URLResourceKey> = [
            .isDirectoryKey, .contentAccessDateKey, .creationDateKey,
            .contentModificationDateKey, .totalFileAllocatedSizeKey, .fileAllocatedSizeKey
        ]
        guard let values = try? url.resourceValues(forKeys: keys) else { return nil }

        let isDirectory = values.isDirectory ?? false
        let size: Int64
        if isDirectory {
            size = try directorySize(url)
        } else {
            size = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        }
        guard size > 0 else { return nil }

        let lastAccess = values.contentAccessDate ?? values.contentModificationDate ?? Date()
        let added = values.creationDate ?? values.contentModificationDate ?? lastAccess
        let finalKind = inferKind ? Self.inferKind(from: url, fallback: kind) : kind

        return FileItem(
            name: url.lastPathComponent,
            path: abbreviate(url),
            size: size,
            kind: finalKind,
            lastAccess: lastAccess,
            dateAdded: added,
            isSafeToRemove: safe
        )
    }

    /// Recursive allocated size of a directory, with cooperative cancellation.
    private nonisolated func directorySize(_ url: URL) throws -> Int64 {
        let keys: [URLResourceKey] = [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .isRegularFileKey]
        guard let enumerator = FileManager.default.enumerator(
            at: url, includingPropertiesForKeys: keys,
            options: [], errorHandler: { _, _ in true }
        ) else { return 0 }

        var total: Int64 = 0
        var counter = 0
        for case let fileURL as URL in enumerator {
            counter += 1
            if counter % 512 == 0 { try Task.checkCancellation() }
            guard let values = try? fileURL.resourceValues(forKeys: Set(keys)),
                  values.isRegularFile == true else { continue }
            total += Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        }
        return total
    }

    private nonisolated func abbreviate(_ url: URL) -> String {
        url.path.replacingOccurrences(of: home.path, with: "~")
    }

    private static func inferKind(from url: URL, fallback: FileKind) -> FileKind {
        switch url.pathExtension.lowercased() {
        case "jpg", "jpeg", "png", "heic", "gif", "tiff", "webp", "psd": return .image
        case "mov", "mp4", "m4v", "avi", "mkv", "webm":                  return .video
        case "mp3", "wav", "aac", "m4a", "flac", "aiff":                 return .audio
        case "pdf", "doc", "docx", "txt", "rtf", "pages", "key", "numbers", "csv": return .document
        case "zip", "dmg", "xip", "tar", "gz", "pkg", "7z", "rar":       return .archive
        case "app":                                                      return .application
        case "log":                                                      return .log
        default:                                                         return fallback
        }
    }
}
