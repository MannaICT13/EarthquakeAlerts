//
//  Theme.swift
//  EarthquakeAlerts
//
//  Design tokens: magnitude color system, spacing, radii, typography.
//  See docs/BRD.md §6 "Magnitude Color System".
//

import SwiftUI

// MARK: - Magnitude category & colors

/// Categorizes an earthquake magnitude into a human label + color, per the BRD.
enum MagnitudeCategory: String {
    case minor      = "Minor"
    case light      = "Light"
    case moderate   = "Moderate"
    case strong     = "Strong"
    case major      = "Major"
    case great      = "Great"

    init(magnitude: Double) {
        switch magnitude {
        case ..<2.5:        self = .minor
        case 2.5..<4.5:     self = .light
        case 4.5..<6.0:     self = .moderate
        case 6.0..<7.0:     self = .strong
        case 7.0..<8.0:     self = .major
        default:            self = .great
        }
    }

    var color: Color {
        switch self {
        case .minor:    return Color(red: 0.30, green: 0.69, blue: 0.49) // green
        case .light:    return Color(red: 0.93, green: 0.77, blue: 0.20) // yellow
        case .moderate: return Color(red: 0.96, green: 0.60, blue: 0.18) // orange
        case .strong:   return Color(red: 0.94, green: 0.42, blue: 0.13) // deep orange
        case .major:    return Color(red: 0.86, green: 0.22, blue: 0.20) // red
        case .great:    return Color(red: 0.72, green: 0.11, blue: 0.32) // crimson
        }
    }

    /// Slightly desaturated background tint for cards/badges.
    var tint: Color { color.opacity(0.16) }
}

// MARK: - Brand colors

extension Color {
    /// Adaptive brand red (from the app icon). Deeper in light mode for contrast,
    /// brighter in dark mode so it pops on dark backgrounds.
    static let brandRed = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.36, blue: 0.30, alpha: 1) // #FF5B4D
            : UIColor(red: 0.78, green: 0.16, blue: 0.16, alpha: 1) // #C62828
    })
}

// MARK: - Design tokens

enum DS {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
    }
}

// MARK: - Reusable card styling

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .strokeBorder(.white.opacity(0.06), lineWidth: 1)
            )
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }
}
