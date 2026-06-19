import SwiftUI

/// A circular progress / score ring with a smooth spring-driven trim.
struct ProgressRing: View {
    var progress: Double            // 0...1
    var tint: Color = .accentColor
    var lineWidth: CGFloat = 10
    var size: CGFloat = Sizing.ringLarge
    var label: AnyView?

    init(progress: Double, tint: Color = .accentColor, lineWidth: CGFloat = 10, size: CGFloat = Sizing.ringLarge, @ViewBuilder label: () -> some View = { EmptyView() }) {
        self.progress = progress
        self.tint = tint
        self.lineWidth = lineWidth
        self.size = size
        self.label = AnyView(label())
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.quaternary, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(progress, 1)))
                .stroke(
                    tint.gradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(Motion.ring, value: progress)
            label
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}

#Preview {
    ProgressRing(progress: 0.72, tint: .green) {
        VStack(spacing: 2) {
            Text("72").font(Typography.scoreNumber)
            Text("Health").font(.caption).foregroundStyle(.secondary)
        }
    }
    .padding()
}
