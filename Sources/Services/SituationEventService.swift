// SituationEventService.swift
// Situation Monitor — JSON event feed fetcher

import Foundation

actor SituationEventService {
    static let shared = SituationEventService()
    private init() {}

    private struct CacheEntry {
        let items: [SituationEvent]
        let timestamp: Date
    }

    private var cache: CacheEntry?

    func fetchEvents() async -> [SituationEvent] {
        if let cache, Date().timeIntervalSince(cache.timestamp) < AppConstants.Cache.news {
            return cache.items
        }

        guard let url = URL(string: AppConstants.API.situationEvents) else { return [] }

        do {
            var request = URLRequest(url: url, timeoutInterval: 15)
            request.setValue("SituationMonitor/1.0 tvOS", forHTTPHeaderField: "User-Agent")

            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                return cache?.items ?? []
            }

            let json = try JSONSerialization.jsonObject(with: data)
            guard let payload = json as? [[String: Any]] else {
                return cache?.items ?? []
            }

            let items = payload
                .compactMap(SituationEvent.init)
                .sorted {
                    if $0.severity != $1.severity {
                        return $0.severity > $1.severity
                    }
                    return $0.createdAt > $1.createdAt
                }

            cache = CacheEntry(items: items, timestamp: Date())
            return items
        } catch {
            return cache?.items ?? []
        }
    }
}
