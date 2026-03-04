// NewsItem.swift
// SituationMonitor — core news article model

import Foundation
import CoreLocation

struct NewsItem: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let url: String
    let source: String
    let publishedAt: Date
    let category: FeedCategory
    var severity: FeedSeverity? = nil
    var entities: [NamedEntity] = []
    var summary: String?
    var locationName: String? = nil
    var latitude: Double? = nil
    var longitude: Double? = nil

    struct NamedEntity: Hashable {
        let text: String
        let type: EntityType

        enum EntityType: String, Hashable {
            case person       = "Person"
            case place        = "Place"
            case organization = "Organization"
        }
    }

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

enum FeedSeverity: Int, CaseIterable, Comparable, Hashable {
    case s1 = 1
    case s2 = 2
    case s3 = 3
    case s4 = 4
    case s5 = 5

    init(rawSeverity: Any?) {
        if let intValue = rawSeverity as? Int,
           let severity = FeedSeverity(rawValue: min(max(intValue, 1), 5)) {
            self = severity
            return
        }

        if let number = rawSeverity as? NSNumber,
           let severity = FeedSeverity(rawValue: min(max(number.intValue, 1), 5)) {
            self = severity
            return
        }

        if let stringValue = rawSeverity as? String {
            let digits = stringValue.filter(\.isNumber)
            if let numeric = Int(digits),
               let severity = FeedSeverity(rawValue: min(max(numeric, 1), 5)) {
                self = severity
                return
            }
        }

        self = .s3
    }

    static func < (lhs: FeedSeverity, rhs: FeedSeverity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var label: String { "S\(rawValue)" }
}

// MARK: - Feed Categories

enum FeedCategory: String, CaseIterable, Identifiable, Codable {
    var id: String { rawValue }

    case topNews   = "Top News"
    case conflict  = "Conflict"
    case political = "Political"
    case humanitarian = "Humanitarian"
    case military  = "Military"
    case economic  = "Economic"
    case disaster  = "Disaster"
    case climate   = "Climate"
    case cyber     = "Cyber"
    case science   = "Science"

    var systemImage: String {
        switch self {
        case .topNews:  return "newspaper"
        case .conflict: return "exclamationmark.triangle"
        case .political: return "building.columns"
        case .humanitarian: return "cross.case"
        case .military: return "shield"
        case .economic: return "chart.line.uptrend.xyaxis"
        case .disaster: return "hurricane"
        case .climate:  return "cloud.sun"
        case .cyber:    return "lock.shield"
        case .science:  return "atom"
        }
    }

    /// Accent colour name (resolved in Color+Theme)
    var accentColorName: String {
        switch self {
        case .topNews:  return "primary"
        case .conflict: return "red"
        case .political: return "blue"
        case .humanitarian: return "teal"
        case .military: return "orange"
        case .economic: return "green"
        case .disaster: return "yellow"
        case .climate:  return "teal"
        case .cyber:    return "purple"
        case .science:  return "blue"
        }
    }
}
