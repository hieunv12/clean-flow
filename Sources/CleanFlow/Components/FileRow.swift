import SwiftUI

/// A single file row with icon, name, path and size — used in multiple lists.
struct FileRow: View {
    let file: FileItem
    var showPath: Bool = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            IconBadge(symbol: file.kind.symbol, tint: file.kind.tint, size: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text(file.name)
                    .font(.body)
                    .lineLimit(1)
                if showPath {
                    Text(file.path)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            Spacer(minLength: Spacing.md)
            if !file.isSafeToRemove {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .help("Flagged by safety rules — review before removing")
            }
            Text(file.size.formattedBytes)
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(file.name), \(file.size.formattedBytes)")
    }
}
