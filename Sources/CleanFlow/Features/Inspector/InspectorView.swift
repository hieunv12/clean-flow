import SwiftUI
import AppKit

/// Trailing inspector — metadata for the currently selected file.
struct InspectorView: View {
    @Environment(AppContainer.self) private var container
    let file: FileItem?

    var body: some View {
        Group {
            if let file {
                content(for: file)
            } else {
                EmptyStateView(
                    symbol: "sidebar.trailing",
                    title: "No selection",
                    message: "Select a file to inspect its details and restore options.",
                    tint: .gray
                )
            }
        }
        .navigationTitle("Inspector")
    }

    private func content(for file: FileItem) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                HStack(spacing: Spacing.md) {
                    IconBadge(symbol: file.kind.symbol, tint: file.kind.tint, size: Sizing.iconBadgeLarge)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(file.name)
                            .font(.headline)
                            .lineLimit(2)
                        Text(file.kind.label)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                metadata(file)

                Divider()

                actions(file)

                Spacer(minLength: 0)
            }
            .padding(Spacing.lg)
        }
    }

    private func metadata(_ file: FileItem) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            MetadataRow(label: "Size", value: file.size.formattedBytes, symbol: "internaldrive")
            MetadataRow(label: "Path", value: file.path, symbol: "folder", monospaced: true)
            MetadataRow(label: "Last access", value: file.lastAccess.relativeDescription, symbol: "clock")
            MetadataRow(label: "Added", value: file.dateAdded.shortDescription, symbol: "calendar")
            MetadataRow(
                label: "Safety",
                value: file.isSafeToRemove ? "Safe to remove" : "Review before removing",
                symbol: file.isSafeToRemove ? "checkmark.shield" : "exclamationmark.shield",
                valueTint: file.isSafeToRemove ? .green : .orange
            )
        }
    }

    private func actions(_ file: FileItem) -> some View {
        let exists = Self.fileExists(file)
        return VStack(spacing: Spacing.sm) {
            Button {
                Self.revealInFinder(file)
            } label: {
                Label("Reveal in Finder", systemImage: "magnifyingglass")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
            .disabled(!exists)
            .help(exists ? "Show this item in Finder"
                         : "Unavailable — this item isn't present on disk (sample data)")

            Button(role: .destructive) {
                container.select(nil)
            } label: {
                Label("Move to Quarantine", systemImage: "shippingbox")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
    }

    // MARK: Finder integration

    /// Absolute URL for a `FileItem`, expanding the stored `~`-abbreviated path.
    private static func absoluteURL(for file: FileItem) -> URL {
        URL(fileURLWithPath: (file.path as NSString).expandingTildeInPath)
    }

    private static func fileExists(_ file: FileItem) -> Bool {
        FileManager.default.fileExists(atPath: absoluteURL(for: file).path)
    }

    /// Select the item in Finder. Falls back to revealing its parent folder if
    /// the exact item is gone (e.g. it was just quarantined).
    private static func revealInFinder(_ file: FileItem) {
        let url = absoluteURL(for: file)
        if FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            let parent = url.deletingLastPathComponent()
            if FileManager.default.fileExists(atPath: parent.path) {
                NSWorkspace.shared.activateFileViewerSelecting([parent])
            }
        }
    }
}

private struct MetadataRow: View {
    let label: String
    let value: String
    let symbol: String
    var monospaced: Bool = false
    var valueTint: Tint? = nil

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Image(systemName: symbol)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(monospaced ? .callout.monospaced() : .callout)
                    .foregroundStyle(valueTint?.color ?? .primary)
                    .textSelection(.enabled)
                    .lineLimit(3)
                    .truncationMode(.middle)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}
