import SwiftUI

/// Compact metric tile used on the Dashboard.
struct StatTile: View {
    let symbol: String
    let tint: Tint
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            IconBadge(symbol: symbol, tint: tint)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(value)
                    .font(Typography.statNumber)
                    .contentTransition(.numericText())
                Text(caption)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(caption): \(value)")
    }
}
