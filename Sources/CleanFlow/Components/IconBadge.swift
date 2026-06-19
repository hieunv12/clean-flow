import SwiftUI

/// A rounded, tinted SF Symbol badge used throughout the app.
struct IconBadge: View {
    let symbol: String
    var tint: Tint = .blue
    var size: CGFloat = Sizing.iconBadge

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(tint.soft)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(tint.color)
            )
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        IconBadge(symbol: "sparkles", tint: .indigo)
        IconBadge(symbol: "shippingbox", tint: .orange, size: Sizing.iconBadgeLarge)
        IconBadge(symbol: "hammer", tint: .green)
    }
    .padding()
}
