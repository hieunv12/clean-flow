import Foundation

/// The lifecycle of a scan/clean flow. Drives the Smart Clean UI state machine.
enum ScanPhase: String, Sendable, Equatable, CaseIterable {
    case idle
    case scanning
    case categorizing
    case preview
    case confirming
    case cleaning
    case completed

    var title: String {
        switch self {
        case .idle:         return "Ready to scan"
        case .scanning:     return "Scanning…"
        case .categorizing: return "Categorizing…"
        case .preview:      return "Review"
        case .confirming:   return "Confirm"
        case .cleaning:     return "Cleaning…"
        case .completed:    return "Completed"
        }
    }

    var isBusy: Bool { self == .scanning || self == .categorizing || self == .cleaning }
}

/// A group of files produced by categorization.
struct ScanCategory: Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var detail: String
    var symbol: String
    var tint: Tint
    var items: [FileItem]
    var isSelected: Bool

    init(
        id: UUID = UUID(),
        name: String,
        detail: String,
        symbol: String,
        tint: Tint,
        items: [FileItem],
        isSelected: Bool = true
    ) {
        self.id = id
        self.name = name
        self.detail = detail
        self.symbol = symbol
        self.tint = tint
        self.items = items
        self.isSelected = isSelected
    }

    var reclaimable: Int64 { items.reduce(0) { $0 + $1.size } }
    var count: Int { items.count }
}

/// The complete result of a scan.
struct ScanResult: Identifiable, Sendable {
    let id: UUID
    var categories: [ScanCategory]
    var scannedAt: Date
    var filesScanned: Int

    init(id: UUID = UUID(), categories: [ScanCategory], scannedAt: Date, filesScanned: Int) {
        self.id = id
        self.categories = categories
        self.scannedAt = scannedAt
        self.filesScanned = filesScanned
    }

    var reclaimable: Int64 { categories.reduce(0) { $0 + $1.reclaimable } }
    var totalItems: Int { categories.reduce(0) { $0 + $1.count } }
}

/// Streamed progress event emitted by `ScanService`.
struct ScanProgress: Sendable {
    var phase: ScanPhase
    var fraction: Double
    var scannedPath: String?
    var result: ScanResult?

    init(phase: ScanPhase, fraction: Double, scannedPath: String? = nil, result: ScanResult? = nil) {
        self.phase = phase
        self.fraction = fraction
        self.scannedPath = scannedPath
        self.result = result
    }
}
