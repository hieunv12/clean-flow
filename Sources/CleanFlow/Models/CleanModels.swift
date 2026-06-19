import Foundation

/// A toggleable rule that controls what scans pick up and what is auto-selected.
struct CleanRule: Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var detail: String
    var symbol: String
    var isEnabled: Bool

    init(id: UUID = UUID(), name: String, detail: String, symbol: String, isEnabled: Bool) {
        self.id = id
        self.name = name
        self.detail = detail
        self.symbol = symbol
        self.isEnabled = isEnabled
    }
}

/// Streamed progress while quarantining files.
struct CleanProgress: Sendable {
    var fraction: Double
    var currentName: String?
    var job: CleanJob?
}

enum CleanJobStatus: String, Sendable {
    case completed, restored

    var label: String { self == .completed ? "Cleaned" : "Restored" }
    var symbol: String { self == .completed ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill" }
    var tint: Tint { self == .completed ? .green : .blue }
}

/// A record of one clean operation, shown in History.
struct CleanJob: Identifiable, Hashable, Sendable {
    let id: UUID
    var date: Date
    var summary: String
    var bytesFreed: Int64
    var itemCount: Int
    var status: CleanJobStatus
    /// The quarantined items so they can be restored.
    var items: [FileItem]

    init(
        id: UUID = UUID(),
        date: Date,
        summary: String,
        bytesFreed: Int64,
        itemCount: Int,
        status: CleanJobStatus = .completed,
        items: [FileItem] = []
    ) {
        self.id = id
        self.date = date
        self.summary = summary
        self.bytesFreed = bytesFreed
        self.itemCount = itemCount
        self.status = status
        self.items = items
    }
}

/// A file currently held in quarantine — restorable, deleted later.
struct QuarantineItem: Identifiable, Hashable, Sendable {
    let id: UUID
    var file: FileItem
    var quarantinedAt: Date
    var jobID: UUID

    init(id: UUID = UUID(), file: FileItem, quarantinedAt: Date, jobID: UUID) {
        self.id = id
        self.file = file
        self.quarantinedAt = quarantinedAt
        self.jobID = jobID
    }
}

/// A set of files detected as duplicates of one another.
struct DuplicateGroup: Identifiable, Hashable, Sendable {
    let id: UUID
    var representativeName: String
    var kind: FileKind
    var files: [FileItem]

    init(id: UUID = UUID(), representativeName: String, kind: FileKind, files: [FileItem]) {
        self.id = id
        self.representativeName = representativeName
        self.kind = kind
        self.files = files
    }

    /// Space reclaimable if all but one copy are removed.
    var reclaimable: Int64 {
        guard let smallest = files.map(\.size).min() else { return 0 }
        return files.reduce(0) { $0 + $1.size } - smallest
    }
    var copyCount: Int { files.count }
}

/// An installed application entry for the Applications screen.
struct AppEntry: Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var bundleID: String
    var size: Int64
    var lastUsed: Date
    var symbol: String
    var tint: Tint

    init(
        id: UUID = UUID(),
        name: String,
        bundleID: String,
        size: Int64,
        lastUsed: Date,
        symbol: String,
        tint: Tint
    ) {
        self.id = id
        self.name = name
        self.bundleID = bundleID
        self.size = size
        self.lastUsed = lastUsed
        self.symbol = symbol
        self.tint = tint
    }
}
