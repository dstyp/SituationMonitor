// SituationEvent.swift
// Situation Monitor — structured alert feed item from monitor-the-situation.com

import Foundation
import CoreLocation

struct SituationEvent: Identifiable {
    let id: String
    let title: String
    let detail: String
    let category: Category
    let severity: FeedSeverity
    let region: String
    let coordinate: CLLocationCoordinate2D?
    let createdAt: Date

    enum Category: String, CaseIterable, Hashable {
        case conflict
        case political
        case humanitarian
        case economic
        case disaster

        init(rawCategory: String?, fallbackText: String) {
            let normalized = (rawCategory ?? fallbackText)
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()

            if normalized.contains("conflict") || normalized.contains("military") || normalized.contains("war") {
                self = .conflict
            } else if normalized.contains("humanitarian") || normalized.contains("refugee") || normalized.contains("aid") {
                self = .humanitarian
            } else if normalized.contains("economic") || normalized.contains("market") || normalized.contains("finance") {
                self = .economic
            } else if normalized.contains("disaster") || normalized.contains("storm") || normalized.contains("earthquake") || normalized.contains("wildfire") {
                self = .disaster
            } else {
                self = .political
            }
        }

        var feedCategory: FeedCategory {
            switch self {
            case .conflict:     return .conflict
            case .political:    return .political
            case .humanitarian: return .humanitarian
            case .economic:     return .economic
            case .disaster:     return .disaster
            }
        }
    }

    init?(_ payload: [String: Any]) {
        let title = Self.string(in: payload, keys: ["title", "headline", "name"])
        guard !title.isEmpty else { return nil }

        let detail = Self.string(in: payload, keys: ["description", "details", "summary"])
        let region = Self.string(in: payload, keys: ["region", "location", "country"], default: "Global")
        let category = Category(
            rawCategory: Self.string(in: payload, keys: ["category", "type"]),
            fallbackText: title + " " + detail
        )
        let severity = FeedSeverity(rawSeverity: payload["severity"] ?? payload["level"] ?? payload["priority"])
        let createdAt = Self.date(in: payload, keys: ["created_at", "createdAt", "published_at", "timestamp"]) ?? .now

        let latitude = Self.double(in: payload, keys: ["latitude", "lat"])
        let longitude = Self.double(in: payload, keys: ["longitude", "lon", "lng"])
        let coordinate: CLLocationCoordinate2D? = {
            guard let latitude, let longitude else { return nil }
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }()

        self.id = Self.string(in: payload, keys: ["id"], default: UUID().uuidString)
        self.title = title
        self.detail = detail
        self.category = category
        self.severity = severity
        self.region = region
        self.coordinate = coordinate
        self.createdAt = createdAt
    }

    var asNewsItem: NewsItem {
        NewsItem(
            id: "event-\(id)",
            title: title,
            description: detail,
            url: "https://monitor-the-situation.com",
            source: "Situation Monitor",
            publishedAt: createdAt,
            category: category.feedCategory,
            severity: severity,
            locationName: region,
            latitude: coordinate?.latitude,
            longitude: coordinate?.longitude
        )
    }

    private static func string(
        in payload: [String: Any],
        keys: [String],
        default defaultValue: String = ""
    ) -> String {
        for key in keys {
            if let value = payload[key] as? String, !value.isEmpty {
                return value
            }
        }
        return defaultValue
    }

    private static func double(in payload: [String: Any], keys: [String]) -> Double? {
        for key in keys {
            if let value = payload[key] as? Double { return value }
            if let value = payload[key] as? NSNumber { return value.doubleValue }
            if let value = payload[key] as? String, let parsed = Double(value) { return parsed }
        }
        return nil
    }

    private static func date(in payload: [String: Any], keys: [String]) -> Date? {
        for key in keys {
            if let value = payload[key] as? TimeInterval {
                return Date(timeIntervalSince1970: value > 1_000_000_000_000 ? value / 1000 : value)
            }
            if let value = payload[key] as? NSNumber {
                let interval = value.doubleValue
                return Date(timeIntervalSince1970: interval > 1_000_000_000_000 ? interval / 1000 : interval)
            }
            if let value = payload[key] as? String {
                if let parsed = ISO8601DateFormatter().date(from: value) {
                    return parsed
                }

                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "en_US_POSIX")
                formatter.timeZone = TimeZone(secondsFromGMT: 0)
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                if let parsed = formatter.date(from: value) {
                    return parsed
                }
            }
        }
        return nil
    }
}
