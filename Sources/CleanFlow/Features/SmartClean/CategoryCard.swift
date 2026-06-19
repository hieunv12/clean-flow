import SwiftUI

/// A selectable category card showing a preview of its files.
struct CategoryCard: View {
    let category: ScanCategory
    let onToggle: () -> Void
    let onSelectFile: (FileItem) -> Void

    private var previewFiles: [FileItem] { Array(category.items.prefix(3)) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            header
            Divider()
            VStack(spacing: Spacing.xs) {
                ForEach(previewFiles) { file in
                    Button { onSelectFile(file) } label: {
                        FileRow(file: file, showPath: false)
                    }
                    .buttonStyle(.plain)
                }
                if category.count > previewFiles.count {
                    HStack {
                        Text("+\(category.count - previewFiles.count) more")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                }
            }
        }
        .cardSurface()
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .stroke(category.isSelected ? category.tint.color.opacity(0.6) : .clear, lineWidth: 1.5)
        )
        .animation(Motion.quick, value: category.isSelected)
    }

    private var header: some View {
        HStack(spacing: Spacing.md) {
            IconBadge(symbol: category.symbol, tint: category.tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(category.name).font(.headline)
                Text("\(category.count) items • \(category.reclaimable.formattedBytes)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: Binding(get: { category.isSelected }, set: { _ in onToggle() }))
                .toggleStyle(.checkbox)
                .labelsHidden()
                .accessibilityLabel("Select \(category.name)")
        }
    }
}
