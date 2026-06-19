import SwiftUI

struct ApplicationsView: View {
    @Environment(AppContainer.self) private var container
    @State private var apps: [AppEntry] = []
    @State private var query: String = ""

    private var filtered: [AppEntry] {
        let base = apps.sorted { $0.size > $1.size }
        guard !query.isEmpty else { return base }
        return base.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private var totalBytes: Int64 { apps.reduce(0) { $0 + $1.size } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SectionHeader("Applications",
                              subtitle: "\(apps.count) apps • \(totalBytes.formattedBytes)")

                VStack(spacing: 0) {
                    ForEach(filtered) { app in
                        AppRow(app: app) {
                            // Uninstall flow would move the bundle + leftovers to quarantine.
                        }
                        if app.id != filtered.last?.id { Divider() }
                    }
                }
                .cardSurface(padding: Spacing.sm)
            }
            .padding(Spacing.xl)
        }
        .background(.background)
        .searchable(text: $query, placement: .toolbar, prompt: "Search apps")
        .task {
            apps = await container.services.index.applications()
        }
    }
}

private struct AppRow: View {
    let app: AppEntry
    let onUninstall: () -> Void
    @State private var hovering = false

    private var isStale: Bool {
        app.lastUsed < Date(timeIntervalSinceNow: -120 * 86_400)
    }

    var body: some View {
        HStack(spacing: Spacing.md) {
            IconBadge(symbol: app.symbol, tint: app.tint, size: Sizing.iconBadgeLarge)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Spacing.sm) {
                    Text(app.name).font(.body.weight(.medium))
                    if isStale {
                        Text("Unused")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(.orange.opacity(0.18), in: Capsule())
                            .foregroundStyle(.orange)
                    }
                }
                Text(app.bundleID).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text(app.size.formattedBytes).font(.callout.monospacedDigit())
                Text("Used \(app.lastUsed.relativeDescription)")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            Button(role: .destructive, action: onUninstall) {
                Label("Uninstall", systemImage: "trash")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.borderless)
            .opacity(hovering ? 1 : 0.35)
            .help("Uninstall \(app.name)")
        }
        .padding(.vertical, Spacing.sm)
        .padding(.horizontal, Spacing.sm)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .animation(Motion.gentle, value: hovering)
    }
}
