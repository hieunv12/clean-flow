import Foundation

/// A single file (or bundle) surfaced by a scan. Pure value type, `Sendable`,
/// safe to pass across actor boundaries.
struct FileItem: Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var path: String
    var size: Int64
    var kind: FileKind
    var lastAccess: Date
    var dateAdded: Date
    /// Whether the safety heuristics consider this file safe to quarantine.
    var isSafeToRemove: Bool

    init(
        id: UUID = UUID(),
        name: String,
        path: String,
        size: Int64,
        kind: FileKind,
        lastAccess: Date,
        dateAdded: Date,
        isSafeToRemove: Bool = true
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.size = size
        self.kind = kind
        self.lastAccess = lastAccess
        self.dateAdded = dateAdded
        self.isSafeToRemove = isSafeToRemove
    }
}

enum FileKind: String, Sendable, CaseIterable, Hashable {
    case cache, log, image, video, audio, document, application, archive, developer, other

    var label: String {
        switch self {
        case .cache:       return "Cache"
        case .log:         return "Log"
        case .image:       return "Image"
        case .video:       return "Video"
        case .audio:       return "Audio"
        case .document:    return "Document"
        case .application: return "Application"
        case .archive:     return "Archive"
        case .developer:   return "Developer"
        case .other:       return "File"
        }
    }

    var symbol: String {
        switch self {
        case .cache:       return "shippingbox"
        case .log:         return "doc.text"
        case .image:       return "photo"
        case .video:       return "film"
        case .audio:       return "waveform"
        case .document:    return "doc"
        case .application: return "app"
        case .archive:     return "archivebox"
        case .developer:   return "hammer"
        case .other:       return "doc.questionmark"
        }
    }

    var tint: Tint {
        switch self {
        case .cache:       return .orange
        case .log:         return .yellow
        case .image:       return .pink
        case .video:       return .purple
        case .audio:       return .indigo
        case .document:    return .blue
        case .application: return .teal
        case .archive:     return .gray
        case .developer:   return .green
        case .other:       return .gray
        }
    }
}
