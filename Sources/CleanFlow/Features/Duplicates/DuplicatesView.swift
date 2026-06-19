import SwiftUI

struct DuplicatesView: View {
    @Environment(AppContainer.self) private var container
    private var model: DuplicateViewModel { container.duplicates }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SectionHeader("Duplicates",
                              subtitle: "\(model.groups.count) groups • \(model.reclaimable.formattedBytes) reclaimable") {
                    Picker("Rule", selection: Binding(
                        get: { model.keepRule },
                        set: { model.keepRule = $0; model.applyRule() }
                    )) {
                        ForEach(DuplicateViewModel.KeepRule.allCases) { rule in
                            Text(rule.title).tag(rule)
                        }
                    }
                    .pickerStyle(.menu)
                    .fixedSize()
                }

                if model.groups.isEmpty {
                    EmptyStateView(symbol: "square.on.square",
                                   title: "No duplicates",
                                   message: "Your library looks tidy.", tint: .purple)
                        .frame(height: 320)
                } else {
                    ForEach(model.groups) { group in
                        DuplicateGroupCard(group: group, model: model) { file in
                            container.select(file)
                        }
                    }
                }
            }
            .padding(Spacing.xl)
        }
        .background(.background)
        .safeAreaInset(edge: .bottom) {
            if model.markedCount > 0 {
                ActionBar(
                    title: "\(model.markedCount) copies • \(model.reclaimable.formattedBytes)",
                    actionTitle: "Move to Quarantine",
                    tint: .purple
                ) {
                    // Wired to CleanService in a full build.
                }
            }
        }
        .task { await model.load() }
    }
}

private struct DuplicateGroupCard: View {
    let group: DuplicateGroup
    let model: DuplicateViewModel
    let onSelect: (FileItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(spacing: Spacing.md) {
                IconBadge(symbol: group.kind.symbol, tint: group.kind.tint)
                VStack(alignment: .leading, spacing: 1) {
                    Text(group.representativeName).font(.headline)
                    Text("\(group.copyCount) copies • \(group.reclaimable.formattedBytes) reclaimable")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            Divider()
            ForEach(group.files) { file in
                HStack(spacing: Spacing.md) {
                    Toggle("", isOn: Binding(
                        get: { model.isMarked(file) },
                        set: { _ in model.toggle(file) }
                    ))
                    .toggleStyle(.checkbox)
                    .labelsHidden()
                    .accessibilityLabel("Mark \(file.name) for removal")

                    Button { onSelect(file) } label: {
                        FileRow(file: file)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .cardSurface()
    }
}
