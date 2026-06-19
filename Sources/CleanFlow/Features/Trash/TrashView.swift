import SwiftUI

/// Quarantine — files are held here before permanent deletion and can be restored.
struct TrashView: View {
    @Environment(AppContainer.self) private var container
    @State private var items: [QuarantineItem] = []
    @State private var showPurgeConfirm = false

    private var totalBytes: Int64 { items.reduce(0) { $0 + $1.file.size } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SectionHeader("Quarantine",
                              subtitle: "\(items.count) items • \(totalBytes.formattedBytes)") {
                    if !items.isEmpty {
                        Button(role: .destructive) { showPurgeConfirm = true } label: {
                            Label("Empty", systemImage: "trash")
                        }
                    }
                }

                if items.isEmpty {
                    EmptyStateView(symbol: "shippingbox",
                                   title: "Quarantine is empty",
                                   message: "Cleaned files land here first. Nothing is permanently deleted until you empty it.",
                                   tint: .gray)
                        .frame(height: 320)
                } else {
                    Label("Items are safe to restore. Emptying deletes them permanently.",
                          systemImage: "info.circle")
                        .font(.callout).foregroundStyle(.secondary)

                    VStack(spacing: 0) {
                        ForEach(items) { item in
                            HStack(spacing: Spacing.md) {
                                Button { container.select(item.file) } label: {
                                    FileRow(file: item.file)
                                }
                                .buttonStyle(.plain)
                                Button("Restore") {
                                    Task { await restore(item) }
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                            }
                            .padding(.vertical, Spacing.xs)
                            if item.id != items.last?.id { Divider() }
                        }
                    }
                    .cardSurface(padding: Spacing.sm)
                }
            }
            .padding(Spacing.xl)
        }
        .background(.background)
        .task { await reload() }
        .confirmationDialog("Permanently delete \(items.count) items?",
                            isPresented: $showPurgeConfirm, titleVisibility: .visible) {
            Button("Delete Permanently", role: .destructive) {
                Task { await purgeAll() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This cannot be undone.")
        }
    }

    private func reload() async {
        items = await container.services.storage.quarantine()
    }

    private func restore(_ item: QuarantineItem) async {
        await container.services.storage.purge(item.id)
        await container.services.storage.restore(jobID: item.jobID)
        await reload()
    }

    private func purgeAll() async {
        await container.services.storage.purgeAll()
        await reload()
    }
}
