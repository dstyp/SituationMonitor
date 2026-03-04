// MilitaryOverlays.swift
// Situation Monitor — seeded tactical overlays for aircraft, ships, and ground units

import Foundation
import CoreLocation

struct MilitaryOverlay: Identifiable {
    let id: String
    let name: String
    let coordinate: CLLocationCoordinate2D
    let type: Kind
    let detail: String

    enum Kind: String, CaseIterable {
        case ground = "Ground"
        case aircraft = "Aircraft"
        case naval = "Naval"

        var systemImage: String {
            switch self {
            case .ground:   return "car.side.fill"
            case .aircraft: return "airplane"
            case .naval:    return "ferry.fill"
            }
        }
    }
}

enum MilitaryOverlays {
    static let all: [MilitaryOverlay] = [
        .init(
            id: "baltic-air",
            name: "Baltic Patrol",
            coordinate: .init(latitude: 57.6, longitude: 19.8),
            type: .aircraft,
            detail: "Persistent ISR corridor over the Baltic approaches"
        ),
        .init(
            id: "med-fleet",
            name: "Eastern Med Group",
            coordinate: .init(latitude: 33.8, longitude: 34.9),
            type: .naval,
            detail: "Carrier and escort presence in the Eastern Mediterranean"
        ),
        .init(
            id: "poland-logistics",
            name: "Poland Logistics",
            coordinate: .init(latitude: 52.3, longitude: 21.0),
            type: .ground,
            detail: "Ground convoy routing near the eastern NATO flank"
        ),
        .init(
            id: "red-sea-transit",
            name: "Red Sea Transit",
            coordinate: .init(latitude: 15.0, longitude: 42.2),
            type: .naval,
            detail: "Escort posture along the Bab-el-Mandeb corridor"
        ),
        .init(
            id: "taiwan-cap",
            name: "Taiwan CAP",
            coordinate: .init(latitude: 24.3, longitude: 121.4),
            type: .aircraft,
            detail: "Airborne patrol track across the first island chain"
        ),
    ]
}
