// EarthquakeService.swift
// SituationMonitor — USGS earthquake feed
//
// Fetches GeoJSON directly from earthquake.usgs.gov — free, no key required.
// Endpoint: significant_week (major events) or 2.5_day (more events).

import Foundation
import CoreLocation

actor EarthquakeService {
    static let shared = EarthquakeService()
    private init() {}

    private var cache: (events: [EarthquakeEvent], timestamp: Date)?

    // MARK: - Public API

    func fetch() async -> [EarthquakeEvent] {
        if let c = cache, Date().timeIntervalSince(c.timestamp) < AppConstants.Cache.earthquakes {
            return c.events
        }

        // Try significant_week first; if empty fall back to 2.5_day
        if let events = await _fetch(from: AppConstants.API.usgsSignificantWeek), !events.isEmpty {
            cache = (events, Date())
            return events
        }
        if let events = await _fetch(from: AppConstants.API.usgsAllDay) {
            cache = (events, Date())
            return events
        }
        return cache?.events ?? []
    }

    // MARK: - Private

    private func _fetch(from urlString: String) async -> [EarthquakeEvent]? {
        guard let url = URL(string: urlString) else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return parseGeoJSON(data)
        } catch {
            return nil
        }
    }

    private func parseGeoJSON(_ data: Data) -> [EarthquakeEvent] {
        guard
            let json     = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let features = json["features"] as? [[String: Any]]
        else { return [] }

        return features.compactMap { feature -> EarthquakeEvent? in
            guard
                let props  = feature["properties"] as? [String: Any],
                let geom   = feature["geometry"]   as? [String: Any],
                let coords = geom["coordinates"]   as? [Double],
                let id     = feature["id"]          as? String,
                let mag    = props["mag"]            as? Double,
                let place  = props["place"]          as? String,
                let timeMs = props["time"]           as? Double,
                let detail = props["url"]            as? String
            else { return nil }

            let title = props["title"] as? String ?? "M\(String(format: "%.1f", mag)) – \(place)"
            let date  = Date(timeIntervalSince1970: timeMs / 1000)
            let coord = CLLocationCoordinate2D(latitude: coords[1], longitude: coords[0])
            let depth = coords.count > 2 ? coords[2] : 0

            return EarthquakeEvent(
                id:        id,
                title:     title,
                magnitude: mag,
                place:     place,
                time:      date,
                coordinate: coord,
                depth:     depth,
                detailURL: detail
            )
        }
        .filter { $0.magnitude >= 2.5 }
        .sorted  { $0.magnitude > $1.magnitude }
    }
}
