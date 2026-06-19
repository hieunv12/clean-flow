import SwiftUI

/// Semantic accent tints used by categories and badges. Kept as a `Sendable`
/// enum so models stay free of `Color` while UI still maps to system colors.
enum Tint: String, Sendable, CaseIterable, Hashable {
    case blue, green, teal, indigo, purple, pink, orange, yellow, red, gray

    var color: Color {
        switch self {
        case .blue:   return .blue
        case .green:  return .green
        case .teal:   return .teal
        case .indigo: return .indigo
        case .purple: return .purple
        case .pink:   return .pink
        case .orange: return .orange
        case .yellow: return .yellow
        case .red:    return .red
        case .gray:   return .secondary
        }
    }

    /// Soft fill used behind icons.
    var soft: Color { color.opacity(0.16) }
}
