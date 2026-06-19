import SwiftUI

struct HistoryView: View {
    @Environment(AppContainer.self) private var container
    @State private var jobs: [CleanJob] = []

    private var totalFreed: Int64 {
        jobs.filter { $0.status == .completed }.reduce(0) { $0 + $1.bytesFreed }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SectionHeader("History",
                              subtitle: "\(totalFreed.formattedBytes) reclaimed all-time")

                if jobs.isEmpty {
                    EmptyStateView(symbol: "clock.arrow.circlepath",
                                   title: "No history yet",
                                   message: "Completed cleans appear here on a timeline.",
                                   tint: .green)
                        .frame(height: 320)
                } else {
                    timeline
                }
            }
            .padding(Spacing.xl)
        }
        .background(.background)
        .task { await reload() }
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(jobs.enumerated()), id: \.element.id) { index, job in
                HStack(alignment: .top, spacing: Spacing.md) {
                    VStack(spacing: 0) {
                        Image(systemName: job.status.symbol)
                            .foregroundStyle(job.status.tint.color)
                            .font(.title3)
                        if index != jobs.count - 1 {
                            Rectangle()
                                .fill(.separator)
                                .frame(width: 1.5)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .frame(width: 24)

                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        HStack {
                            Text(job.summary).font(.headline)
                            Spacer()
                            Text(job.bytesFreed.formattedBytes)
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: Spacing.sm) {
                            Text(job.date.relativeDescription)
                            Text("•")
                            Text("\(job.itemCount) items")
                            Text("•")
                            Text(job.status.label)
                                .foregroundStyle(job.status.tint.color)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        if job.status == .completed {
                            Button("Restore this clean") {
                                Task { await restore(job) }
                            }
                            .buttonStyle(.link)
                            .font(.callout)
                        }
                    }
                    .padding(.bottom, Spacing.lg)
                }
            }
        }
        .cardSurface()
    }

    private func reload() async {
        jobs = await container.services.storage.jobs()
    }

    private func restore(_ job: CleanJob) async {
        await container.services.storage.restore(jobID: job.id)
        await reload()
    }
}
