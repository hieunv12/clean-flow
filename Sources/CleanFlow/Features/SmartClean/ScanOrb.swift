import SwiftUI

/// The animated scan indicator. A progress ring that breathes while busy,
/// using a phase animator for a restrained, non-bouncy pulse.
struct ScanOrb: View {
    let phase: ScanPhase
    let fraction: Double

    var body: some View {
        ProgressRing(
            progress: phase.isBusy ? max(fraction, 0.04) : (phase == .idle ? 0 : 1),
            tint: tint,
            lineWidth: 12,
            size: Sizing.ringLarge
        ) {
            content
        }
        .phaseAnimator([1.0, 1.04], trigger: phase.isBusy) { ring, scale in
            ring.scaleEffect(phase.isBusy ? scale : 1)
        } animation: { _ in
            .easeInOut(duration: 1.1)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .idle:
            Image(systemName: "sparkles")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(.tint)
        case .scanning, .categorizing, .cleaning:
            VStack(spacing: 2) {
                Text("\(Int(fraction * 100))%")
                    .font(Typography.scoreNumber)
                    .contentTransition(.numericText())
                    .monospacedDigit()
                Text(phase.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        default:
            Image(systemName: "checkmark")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(.green)
        }
    }

    private var tint: Color {
        switch phase {
        case .cleaning: return .orange
        case .completed: return .green
        default: return .accentColor
        }
    }
}
