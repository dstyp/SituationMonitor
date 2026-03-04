// Color+Theme.swift
// SituationMonitor — 10-foot dark theme colour palette
//
// High contrast on a dark background, optimised for viewing at distance.
// All colours are defined here so they can be tweaked in one place.

import SwiftUI

extension Color {

    // MARK: - Core Palette

    /// Near-black background — slightly lifted from pure black for a softer dark-room base
    static let MTSBackground = Color(hex: "#080810")

    /// Slightly elevated surface for cards, sidebars
    static let MTSSurface    = Color(hex: "#111120")

    /// Subtle border for separators and card outlines
    static let MTSBorder     = Color(hex: "#252538")

    /// Primary text — near-white for readability at distance
    static let MTSPrimary    = Color(hex: "#eeeef5")

    /// Secondary text — muted blue-grey
    static let MTSSecondary  = Color(hex: "#8888aa")

    /// Accent blue — used for focus rings, links, badges
    static let MTSAccent     = Color(hex: "#3d8bfe")

    // MARK: - Category Colours

    static let MTSConflict  = Color(hex: "#ff4444")
    static let MTSPolitical = Color(hex: "#60a5fa")
    static let MTSAid       = Color(hex: "#14b8a6")
    static let MTSMilitary  = Color(hex: "#ff8c00")
    static let MTSEconomic  = Color(hex: "#22c55e")
    static let MTSDisaster  = Color(hex: "#f59e0b")
    static let MTSClimate   = Color(hex: "#06b6d4")
    static let MTSCyber     = Color(hex: "#a855f7")
    static let MTSScience   = Color(hex: "#3d8bfe")

    // MARK: - Severity Colours (earthquakes, alerts)

    static let MTSSeverityMinor    = Color(hex: "#facc15")
    static let MTSSeverityModerate = Color(hex: "#f97316")
    static let MTSSeverityStrong   = Color(hex: "#ef4444")
    static let MTSSeverityMajor    = Color(hex: "#a855f7")

    // MARK: - Hex Initialiser

    init(hex: String) {
        var h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Category → Colour Mapping

extension FeedCategory {
    var color: Color {
        switch self {
        case .topNews:  return .MTSAccent
        case .conflict: return .MTSConflict
        case .political: return .MTSPolitical
        case .humanitarian: return .MTSAid
        case .military: return .MTSMilitary
        case .economic: return .MTSEconomic
        case .disaster: return .MTSDisaster
        case .climate:  return .MTSClimate
        case .cyber:    return .MTSCyber
        case .science:  return .MTSScience
        }
    }
}

extension SituationEvent.Category {
    var color: Color {
        feedCategory.color
    }
}

extension FeedSeverity {
    var color: Color {
        switch self {
        case .s1: return Color(hex: "#38bdf8")
        case .s2: return Color(hex: "#22c55e")
        case .s3: return Color(hex: "#f59e0b")
        case .s4: return Color(hex: "#f97316")
        case .s5: return Color(hex: "#ef4444")
        }
    }
}

extension MilitaryOverlay.Kind {
    var color: Color {
        switch self {
        case .ground:   return .MTSMilitary
        case .aircraft: return .MTSAccent
        case .naval:    return .MTSAid
        }
    }
}

// MARK: - Earthquake Severity → Colour

extension EarthquakeEvent.Severity {
    var color: Color {
        switch self {
        case .minor:    return .MTSSeverityMinor
        case .moderate: return .MTSSeverityModerate
        case .strong:   return .MTSSeverityStrong
        case .major:    return .MTSSeverityMajor
        }
    }
}
