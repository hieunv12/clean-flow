import SwiftUI

struct SmartCleanView: View {
    @Environment(AppContainer.self) private var container
    @Namespace private var animation

    private var model: ScanViewModel { container.scan }

    private let columns = [GridItem(.adaptive(minimum: 260), spacing: Spacing.md)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                switch model.phase {
                case .idle:
                    idleHeader
                case .scanning, .categorizing:
                    scanningHeader
                case .preview, .confirming:
                    previewHeader
                case .cleaning:
                    cleaningHeader
                case .completed:
                    completedHeader
                }

                if model.phase == .preview || model.phase == .confirming {
                    categoryGrid
                }
            }
            .padding(Spacing.xl)
            .animation(Motion.smooth, value: model.phase)
        }
        .background(.background)
        .toolbar { toolbarContent }
    }

    // MARK: Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            if model.phase.isBusy {
                Button(role: .cancel) {
                    if model.phase == .cleaning { model.cancelClean() } else { model.cancelScan() }
                } label: {
                    Label("Cancel", systemImage: "stop.circle")
                }
            }
        }
    }

    // MARK: Idle

    private var idleHeader: some View {
        VStack(spacing: Spacing.xl) {
            ScanOrb(phase: .idle, fraction: 0)
                .matchedGeometryEffect(id: "orb", in: animation)

            VStack(spacing: Spacing.sm) {
                Text("Smart Clean")
                    .font(.largeTitle.weight(.semibold))
                Text("Scan caches, logs and developer junk. Nothing is deleted — files move to quarantine first.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 460)
            }

            Button {
                model.startScan()
            } label: {
                Label("Start Scan", systemImage: "sparkles")
                    .font(.body.weight(.semibold))
                    .frame(minWidth: 160)
            }
            .controlSize(.extraLarge)
            .buttonStyle(.borderedProminent)

            if let error = model.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.section)
    }

    // MARK: Scanning

    private var scanningHeader: some View {
        VStack(spacing: Spacing.xl) {
            ScanOrb(phase: model.phase, fraction: model.fraction)
                .matchedGeometryEffect(id: "orb", in: animation)

            VStack(spacing: Spacing.sm) {
                Text(model.phase.title)
                    .font(.title.weight(.semibold))
                Text(model.currentPath ?? "Preparing…")
                    .font(.callout.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: 460)
            }

            ProgressView(value: model.fraction)
                .progressViewStyle(.linear)
                .frame(maxWidth: 360)

            Button(role: .cancel) {
                model.cancelScan()
            } label: {
                Text("Cancel").frame(minWidth: 120)
            }
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.section)
    }

    // MARK: Preview

    private var previewHeader: some View {
        VStack(spacing: Spacing.lg) {
            HStack(alignment: .center, spacing: Spacing.xl) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Ready to clean")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text(model.selectedBytes.formattedBytes)
                        .font(Typography.heroNumber)
                        .contentTransition(.numericText())
                    Text("\(model.selectedCount) items selected of \(model.result?.totalItems ?? 0)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(spacing: Spacing.sm) {
                    Button {
                        model.confirmClean()
                    } label: {
                        Label("Clean Selected", systemImage: "sparkles")
                            .font(.body.weight(.semibold))
                            .frame(minWidth: 160)
                    }
                    .controlSize(.extraLarge)
                    .buttonStyle(.borderedProminent)
                    .disabled(!model.canClean)

                    HStack(spacing: Spacing.md) {
                        Button("Select all") { model.setAllSelected(true) }
                        Button("Deselect all") { model.setAllSelected(false) }
                    }
                    .buttonStyle(.link)
                    .font(.callout)
                }
            }
            .padding(Spacing.xl)
            .glassSurface()

            Label("Files move to Quarantine and can be restored from History.",
                  systemImage: "checkmark.shield")
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var categoryGrid: some View {
        LazyVGrid(columns: columns, spacing: Spacing.md) {
            ForEach(model.categories) { category in
                CategoryCard(category: category) {
                    model.toggle(category)
                } onSelectFile: { file in
                    container.select(file)
                }
            }
        }
    }

    // MARK: Cleaning

    private var cleaningHeader: some View {
        VStack(spacing: Spacing.xl) {
            ScanOrb(phase: .cleaning, fraction: model.fraction)
                .matchedGeometryEffect(id: "orb", in: animation)
            VStack(spacing: Spacing.sm) {
                Text("Moving to quarantine…")
                    .font(.title.weight(.semibold))
                Text(model.currentPath ?? "")
                    .font(.callout.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            ProgressView(value: model.fraction)
                .progressViewStyle(.linear)
                .frame(maxWidth: 360)
            Button(role: .cancel) { model.cancelClean() } label: {
                Text("Stop").frame(minWidth: 120)
            }
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.section)
    }

    // MARK: Completed

    private var completedHeader: some View {
        VStack(spacing: Spacing.xl) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 88))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: model.phase)
                .matchedGeometryEffect(id: "orb", in: animation)

            VStack(spacing: Spacing.sm) {
                Text("All clean")
                    .font(.largeTitle.weight(.semibold))
                if let job = model.lastJob {
                    Text("Reclaimed \(job.bytesFreed.formattedBytes) across \(job.itemCount) items.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: Spacing.md) {
                Button {
                    Task { await model.undoLastClean() }
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                        .frame(minWidth: 120)
                }
                .controlSize(.large)

                Button {
                    model.reset()
                } label: {
                    Text("Done").frame(minWidth: 120)
                }
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.section)
    }
}
