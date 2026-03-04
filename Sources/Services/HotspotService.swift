// HotspotService.swift
// SituationMonitor — dynamic map hotspot derivation from live news
//
// Extracts named place entities from RSS headlines using Apple's NLTagger
// (on-device, no API key needed), geocodes the most-mentioned locations
// via CLGeocoder, and returns them as MapHotspot entries of type .newsEvent.
//
// These "In the News" pins appear alongside the permanent geopolitical
// hotspots and update whenever the news feed refreshes.
//
// Fallback: if geocoding fails or returns empty, the map falls back to
// the static MapHotspots.all list only.

import Foundation
import CoreLocation

actor HotspotService {

    static let shared = HotspotService()
    private init() {}

    private var cache: (hotspots: [MapHotspot], timestamp: Date)?
    private let geocoder = CLGeocoder()

    // MARK: - Public API

    /// Derives dynamic hotspots from the current news items.
    /// Extracts place entities, finds the most-mentioned, and geocodes them.
    func fetch(from newsItems: [NewsItem]) async -> [MapHotspot] {
        // Use cached result if fresh (5-minute TTL)
        if let c = cache, Date().timeIntervalSince(c.timestamp) < 300 {
            return c.hotspots
        }

        // Extract and count place entities across all articles
        let aiService = AIService.shared
        var placeCounts: [String: Int] = [:]

        for item in newsItems.prefix(40) {
            let text     = item.title + " " + item.description
            let entities = aiService.extractEntities(from: text)
            for entity in entities where entity.type == .place {
                let key = entity.text.trimmingCharacters(in: .whitespaces)
                guard key.count > 2 else { continue }
                placeCounts[key, default: 0] += 1
            }
        }

        // Sort by frequency; take top 12 most-mentioned places
        let topPlaces = placeCounts
            .sorted { $0.value > $1.value }
            .prefix(12)
            .map { (name: $0.key, count: $0.value) }

        // Geocode each place — CLGeocoder is sequential (one at a time)
        var hotspots: [MapHotspot] = []
        for entry in topPlaces {
            guard let coord = await geocode(entry.name) else { continue }
            let isMajor = entry.count >= 4
            hotspots.append(MapHotspot(
                id:          "news-\(entry.name.lowercased().replacingOccurrences(of: " ", with: "-"))",
                name:        entry.name,
                coordinate:  coord,
                type:        .newsEvent,
                description: "Mentioned in \(entry.count) recent article\(entry.count == 1 ? "" : "s")"
            ))
            // CLGeocoder requires a short delay between sequential requests
            try? await Task.sleep(nanoseconds: 150_000_000)  // 150ms
        }

        cache = (hotspots, Date())
        return hotspots
    }

    // MARK: - Private

    private func geocode(_ name: String) async -> CLLocationCoordinate2D? {
        do {
            let placemarks = try await geocoder.geocodeAddressString(name)
            return placemarks.first?.location?.coordinate
        } catch {
            return nil
        }
    }
}
