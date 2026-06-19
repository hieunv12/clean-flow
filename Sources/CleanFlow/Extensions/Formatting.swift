import Foundation

extension Int64 {
    /// Human-readable byte string, e.g. "4.2 GB".
    var formattedBytes: String {
        ByteCountFormatter.string(fromByteCount: self, countStyle: .file)
    }
}

extension Date {
    /// Relative description, e.g. "2 hours ago".
    var relativeDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Short absolute description, e.g. "Jun 14, 2026".
    var shortDescription: String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
