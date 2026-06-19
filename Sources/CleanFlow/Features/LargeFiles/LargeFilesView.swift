import SwiftUI

struct LargeFilesView: View {
    @Environment(AppContainer.self) private var container
    @State private var model: LargeFilesViewModel?

    var body: some View {
        Group {
            if let model {
                content(model)
            } else {
                ProgressView().controlSize(.large)
            }
        }
        .task {
            if model == nil { model = LargeFilesViewModel(services: container.services) }
            await model?.load()
        }
    }

    private func content(_ model: LargeFilesViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SectionHeader("Large Files",
                              subtitle: "\(model.sortedFiles.count) files • \(model.totalBytes.formattedBytes) total") {
                    Picker("Sort", selection: Binding(
                        get: { model.sortOrder }, set: { model.sortOrder = $0 }
                    )) {
                        ForEach(LargeFilesViewModel.SortOrder.allCases) { order in
                            Text(order.title).tag(order)
                        }
                    }
                    .pickerStyle(.menu)
                    .fixedSize()
                }

                VStack(spacing: 0) {
                    ForEach(Array(model.sortedFiles.enumerated()), id: \.element.id) { index, file in
                        Button { container.select(file) } label: {
                            LargeFileRow(rank: index + 1, file: file, maxSize: model.sortedFiles.first?.size ?? file.size)
                        }
                        .buttonStyle(.plain)
                        if file.id != model.sortedFiles.last?.id { Divider() }
                    }
                }
                .cardSurface(padding: Spacing.sm)
            }
            .padding(Spacing.xl)
        }
        .background(.background)
    }
}

private struct LargeFileRow: View {
    let rank: Int
    let file: FileItem
    let maxSize: Int64

    private var ratio: Double {
        guard maxSize > 0 else { return 0 }
        return Double(file.size) / Double(maxSize)
    }

    var body: some View {
        HStack(spacing: Spacing.md) {
            Text("\(rank)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 20, alignment: .trailing)
            IconBadge(symbol: file.kind.symbol, tint: file.kind.tint, size: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(file.name).font(.body).lineLimit(1)
                GeometryReader { geo in
                    Capsule()
                        .fill(file.kind.tint.color.opacity(0.25))
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(file.kind.tint.color)
                                .frame(width: max(4, geo.size.width * ratio))
                        }
                }
                .frame(height: 4)
            }
            Spacer()
            Text(file.size.formattedBytes)
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, Spacing.sm)
        .padding(.horizontal, Spacing.sm)
        .contentShape(Rectangle())
    }
}
