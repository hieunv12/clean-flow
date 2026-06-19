import SwiftUI

/// Single source of truth for spacing, radius, sizing and motion.
/// Spacing follows an 4pt base grid; radii stay restrained (no oversized
/// corners) per the brief.
enum Spacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let section: CGFloat = 40
}

enum Radius {
    static let sm: CGFloat = 6
    static let md: CGFloat = 10
    static let lg: CGFloat = 14
    static let xl: CGFloat = 18
}

enum Sizing {
    static let iconBadge: CGFloat = 36
    static let iconBadgeLarge: CGFloat = 44
    static let ringSmall: CGFloat = 88
    static let ringLarge: CGFloat = 168
    static let thumbnail: CGFloat = 52
    static let minCardWidth: CGFloat = 240
}

/// Motion tokens — restrained springs, no excessive bounce.
enum Motion {
    static let quick = Animation.spring(response: 0.32, dampingFraction: 0.86)
    static let smooth = Animation.spring(response: 0.5, dampingFraction: 0.9)
    static let gentle = Animation.easeInOut(duration: 0.28)
    static let ring = Animation.spring(response: 0.7, dampingFraction: 0.92)
}

enum Typography {
    static let heroNumber = Font.system(size: 44, weight: .semibold, design: .rounded)
    static let statNumber = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let scoreNumber = Font.system(size: 40, weight: .bold, design: .rounded)
}
