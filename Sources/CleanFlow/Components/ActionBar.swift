import SwiftUI

/// A pinned bottom action bar used by selection-driven screens.
struct ActionBar: View {
    let title: String
    let actionTitle: String
    var tint: Tint = .blue
    let action: () -> Void

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(tint.color)
            Text(title)
                .font(.callout.weight(.medium))
            Spacer()
            Button(action: action) {
                Label(actionTitle, systemImage: "shippingbox")
                    .font(.body.weight(.semibold))
            }
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .tint(tint.color)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
