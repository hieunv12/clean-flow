import Foundation

/// Builds and serves a lightweight in-memory index of files for the Duplicates
/// and Large Files screens. Mocked here; a real build would walk the file tree
/// with `FileManager.enumerator` and hash contents incrementally.
actor IndexService {
    private var cachedDuplicates: [DuplicateGroup]?
    private var cachedLargeFiles: [FileItem]?

    func duplicateGroups() async -> [DuplicateGroup] {
        if let cachedDuplicates { return cachedDuplicates }
        // Simulate indexing latency.
        try? await Task.sleep(for: .milliseconds(120))
        let groups = MockData.duplicateGroups()
        cachedDuplicates = groups
        return groups
    }

    func largeFiles() async -> [FileItem] {
        if let cachedLargeFiles { return cachedLargeFiles }
        try? await Task.sleep(for: .milliseconds(120))
        let files = MockData.largeFiles()
        cachedLargeFiles = files
        return files
    }

    func applications() async -> [AppEntry] {
        try? await Task.sleep(for: .milliseconds(80))
        return MockData.applications()
    }
}
