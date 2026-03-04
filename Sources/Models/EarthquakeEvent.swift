// EarthquakeEvent.swift
// SituationMonitor — USGS earthquake model

import Foundation
import CoreLocation

struct EarthquakeEvent: Identifiable {
    let id: String
    let title: String
    let magnitude: Double
    let place: String
    let time: Date
    let coordinate: CLLocationCoordinate2D
    let depth: Double       // km
    let detailURL: String

    // MARK: - Derived

    var severity: Severity {
        switch magnitude {
        case ..<4:  return .minor
        case 4..<6: return .moderate
        case 6..<7: return .strong
        default:    return .major
        }
    }

    /// Visual radius in points for map pin
    var pinSize: CGFloat { CGFloat(max(10, magnitude * 12)) }

    enum Severity: String {
        case minor    = "Minor"
        case moderate = "Moderate"
        case strong   = "Strong"
        case major    = "Major"
    }
}
