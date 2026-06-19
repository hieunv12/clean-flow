import SwiftUI

struct DashboardView: View {
    @Environment(AppContainer.self) private var container

    private var model: DashboardViewModel { container.dashboard }

    private let columns = [GridItem(.adaptive(minimum: 220), spacing: Spacing.md)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                hero

                LazyVGrid(columns: columns, spacing: Spacing.md) {
                    StatTile(symbol: "internaldrive", tint: .blue,
                             value: model.reclaimable.formattedBytes, caption: "Reclaimable")
                    StatTile(symbol: "doc.on.doc", tint: .teal,
                             value: model.filesTracked.formatted(), caption: "Files scanned")
                    StatTile(symbol: "shippingbox", tint: .orange,
                             value: model.quarantineBytes.formattedBytes, caption: "In quarantine")
                    StatTile(symbol: "clock", tint: .green,
                             value: model.lastScanDate?.relativeDescription ?? "Never", caption: "Last scan")
                }

                quickActions

                if !model.categorySummary.isEmpty {
                    breakdown
                }

                if !model.recentJobs.isEmpty {
                    recentActivity
                }
            }
            .padding(Spacing.xl)
        }
        .background(.background)
        .task { await model.load() }
        .overlay {
            if model.isLoading && model.reclaimable == 0 {
                ProgressView().controlSize(.large)
            }
        }
    }

    // MARK: Hero

    private var hero: some View {
        HStack(alignment: .center, spacing: Spacing.xl) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Reclaimable space")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text(model.reclaimable.formattedBytes)
                    .font(Typography.heroNumber)
                    .contentTransition(.numericText())
                Text("Across caches, logs and developer artifacts.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button {
                    container.route = .smartClean
                    container.scan.startScan()
                } label: {
                    Label("Run Smart Clean", systemImage: "sparkles")
                        .font(.body.weight(.semibold))
                }
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
                .padding(.top, Spacing.xs)
            }

            Spacer()

            ProgressRing(progress: Double(model.healthScore) / 100, tint: model.healthTint.color, size: Sizing.ringSmall + 24) {
                VStack(spacing: 0) {
                    Text("\(model.healthScore)")
                        .font(Typography.scoreNumber)
                        .contentTransition(.numericText())
                    Text(model.healthLabel)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityLabel("Health score \(model.healthScore), \(model.healthLabel)")
        }
        .padding(Spacing.xl)
        .glassSurface()
    }

    // MARK: Quick actions

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Quick actions").font(.headline)
            HStack(spacing: Spacing.md) {
                QuickAction(symbol: "square.on.square", title: "Find duplicates", tint: .purple) {
                    container.route = .duplicates
                }
                QuickAction(symbol: "externaldrive", title: "Large files", tint: .teal) {
                    container.route = .largeFiles
                }
                QuickAction(symbol: "app.badge", title: "Uninstall apps", tint: .orange) {
                    container.route = .applications
                }
                QuickAction(symbol: "shippingbox", title: "Quarantine", tint: .gray) {
                    container.route = .trash
                }
            }
        }
    }

    // MARK: Breakdown

    private var breakdown: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Storage breakdown").font(.headline)
            VStack(spacing: Spacing.sm) {
                ForEach(model.categorySummary) { category in
                    HStack(spacing: Spacing.md) {
                        IconBadge(symbol: category.symbol, tint: category.tint, size: 30)
                        Text(category.name)
                        Spacer()
                        Text("\(category.count) items")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(category.reclaimable.formattedBytes)
                            .font(.callout.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 80, alignment: .trailing)
                    }
                }
            }
            .cardSurface()
        }
    }

    // MARK: Recent activity

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("Recent activity").font(.headline)
                Spacer()
                Button("View all") { container.route = .history }
                    .buttonStyle(.link)
            }
            VStack(spacing: Spacing.sm) {
                ForEach(model.recentJobs) { job in
                    HStack(spacing: Spacing.md) {
                        Image(systemName: job.status.symbol)
                            .foregroundStyle(job.status.tint.color)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(job.summary).font(.body)
                            Text(job.date.relativeDescription)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(job.bytesFreed.formattedBytes)
                            .font(.callout.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .cardSurface()
        }
    }
}

private struct QuickAction: View {
    let symbol: String
    let title: String
    let tint: Tint
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                IconBadge(symbol: symbol, tint: tint)
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .stroke(tint.color.opacity(hovering ? 0.5 : 0), lineWidth: 1)
            )
            .scaleEffect(hovering ? 1.015 : 1)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(Motion.quick, value: hovering)
    }
}
