import SwiftUI

extension View {
    /// Standard card surface: thin material, hairline border, restrained corner.
    func cardSurface(radius: CGFloat = Radius.lg, padding: CGFloat = Spacing.lg) -> some View {
        self
            .padding(padding)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(.separator.opacity(0.6), lineWidth: 0.5)
            )
    }

    /// A glassy elevated surface used for hero / emphasis cards.
    func glassSurface(radius: CGFloat = Radius.xl) -> some View {
        self
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(.separator.opacity(0.5), lineWidth: 0.5)
            )
    }
}
