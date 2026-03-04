// MapHotspots.swift
// SituationMonitor — geopolitical hotspot map annotations
//
// Permanent annotations for active conflict zones, military flashpoints,
// and strategic chokepoints. Updated manually as the geopolitical landscape
// evolves. These are distinct from earthquake pins (which come from USGS).

import SwiftUI
import CoreLocation

// MARK: - Model

struct MapHotspot: Identifiable {
    let id:          String
    let name:        String
    let coordinate:  CLLocationCoordinate2D
    let type:        HotspotType
    let description: String

    enum HotspotType: String, CaseIterable {
        case conflict   = "Conflict"
        case military   = "Military"
        case strategic  = "Strategic"
        case nuclear    = "Nuclear"
        case economic   = "Economic"
        case newsEvent  = "In the News"   // dynamically derived from RSS feed entities

        var systemImage: String {
            switch self {
            case .conflict:  return "flame.fill"
            case .military:  return "shield.fill"
            case .strategic: return "mappin.fill"
            case .nuclear:   return "atom"
            case .economic:  return "dollarsign.circle.fill"
            case .newsEvent: return "doc.text.fill"
            }
        }

        var color: Color {
            switch self {
            case .conflict:  return Color(hex: "#ff4444")
            case .military:  return Color(hex: "#ff8c00")
            case .strategic: return Color(hex: "#3d8bfe")
            case .nuclear:   return Color(hex: "#a855f7")
            case .economic:  return Color(hex: "#22c55e")
            case .newsEvent: return Color(hex: "#f59e0b")   // amber
            }
        }

        /// Whether this type should appear in the map legend
        var showInLegend: Bool { self != .newsEvent }
    }
}

// MARK: - Data

enum MapHotspots {

    static let all: [MapHotspot] = conflicts + military + strategic

    // MARK: Active Conflict Zones

    static let conflicts: [MapHotspot] = [
        MapHotspot(
            id: "ukraine",
            name: "Ukraine War",
            coordinate: .init(latitude: 49.0, longitude: 31.0),
            type: .conflict,
            description: "Ongoing Russo-Ukrainian War — largest conflict in Europe since WWII"
        ),
        MapHotspot(
            id: "gaza",
            name: "Gaza",
            coordinate: .init(latitude: 31.4, longitude: 34.3),
            type: .conflict,
            description: "Israel–Hamas conflict, humanitarian crisis in Gaza Strip"
        ),
        MapHotspot(
            id: "sudan",
            name: "Sudan",
            coordinate: .init(latitude: 15.5, longitude: 32.5),
            type: .conflict,
            description: "Sudanese civil war — SAF vs. RSF, mass displacement"
        ),
        MapHotspot(
            id: "myanmar",
            name: "Myanmar",
            coordinate: .init(latitude: 19.7, longitude: 96.1),
            type: .conflict,
            description: "Civil war following 2021 military coup"
        ),
        MapHotspot(
            id: "haiti",
            name: "Haiti",
            coordinate: .init(latitude: 18.9, longitude: -72.3),
            type: .conflict,
            description: "Gang violence and state collapse"
        ),
        MapHotspot(
            id: "sahel",
            name: "Sahel",
            coordinate: .init(latitude: 14.0, longitude: 2.0),
            type: .conflict,
            description: "Jihadist insurgencies across Mali, Burkina Faso, Niger"
        ),
        MapHotspot(
            id: "somalia",
            name: "Somalia",
            coordinate: .init(latitude: 5.1, longitude: 46.2),
            type: .conflict,
            description: "Al-Shabaab insurgency, regional instability"
        ),
        MapHotspot(
            id: "drc",
            name: "Eastern DRC",
            coordinate: .init(latitude: -1.6, longitude: 29.2),
            type: .conflict,
            description: "M23 and allied forces, humanitarian crisis"
        ),
        MapHotspot(
            id: "yemen",
            name: "Yemen",
            coordinate: .init(latitude: 15.5, longitude: 48.5),
            type: .conflict,
            description: "Houthi conflict, Red Sea shipping disruption"
        ),
    ]

    // MARK: Military Flashpoints

    static let military: [MapHotspot] = [
        MapHotspot(
            id: "taiwan",
            name: "Taiwan Strait",
            coordinate: .init(latitude: 24.0, longitude: 120.5),
            type: .military,
            description: "PRC–Taiwan tensions, cross-strait military activity"
        ),
        MapHotspot(
            id: "northkorea",
            name: "Korean Peninsula",
            coordinate: .init(latitude: 38.0, longitude: 127.5),
            type: .nuclear,
            description: "DPRK nuclear and missile programme"
        ),
        MapHotspot(
            id: "southchinasea",
            name: "South China Sea",
            coordinate: .init(latitude: 12.0, longitude: 114.0),
            type: .military,
            description: "Territorial disputes — China, Philippines, Vietnam, Malaysia"
        ),
        MapHotspot(
            id: "iran",
            name: "Iran",
            coordinate: .init(latitude: 32.0, longitude: 53.7),
            type: .nuclear,
            description: "Nuclear programme, regional proxy network"
        ),
        MapHotspot(
            id: "kaliningrad",
            name: "Kaliningrad",
            coordinate: .init(latitude: 54.7, longitude: 20.5),
            type: .military,
            description: "Russian military exclave between NATO Poland and Lithuania"
        ),
        MapHotspot(
            id: "balkans",
            name: "Western Balkans",
            coordinate: .init(latitude: 44.0, longitude: 20.5),
            type: .military,
            description: "Serbia–Kosovo tensions, ethnic flashpoints"
        ),
    ]

    // MARK: Strategic Chokepoints

    static let strategic: [MapHotspot] = [
        MapHotspot(
            id: "hormuz",
            name: "Strait of Hormuz",
            coordinate: .init(latitude: 26.6, longitude: 56.3),
            type: .strategic,
            description: "~20% of global oil transits here daily"
        ),
        MapHotspot(
            id: "bab",
            name: "Bab-el-Mandeb",
            coordinate: .init(latitude: 12.6, longitude: 43.3),
            type: .strategic,
            description: "Red Sea gateway — Houthi attacks disrupting shipping"
        ),
        MapHotspot(
            id: "suez",
            name: "Suez Canal",
            coordinate: .init(latitude: 30.6, longitude: 32.3),
            type: .strategic,
            description: "~12% of global trade, critical E-W shipping route"
        ),
        MapHotspot(
            id: "malacca",
            name: "Strait of Malacca",
            coordinate: .init(latitude: 2.5, longitude: 101.5),
            type: .strategic,
            description: "World's busiest shipping lane; Asian energy supply route"
        ),
        MapHotspot(
            id: "gibraltar",
            name: "Strait of Gibraltar",
            coordinate: .init(latitude: 35.9, longitude: -5.6),
            type: .strategic,
            description: "Atlantic–Mediterranean gateway"
        ),
    ]
}
