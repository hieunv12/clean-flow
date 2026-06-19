import SwiftUI

/// Reusable empty / placeholder state built on `ContentUnavailableView` styling.
struct EmptyStateView: View {
    let symbol: String
    let title: String
    var message: String?
    var tint: Tint = .gray

    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(tint.color.opacity(0.7))
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .font(.headline)
                if let message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: 320)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}
