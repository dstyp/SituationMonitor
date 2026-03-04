// RSSService.swift
// SituationMonitor — concurrent RSS feed fetcher
//
// Fetches all configured feeds concurrently using TaskGroup.
// Results are cached per URL to avoid hammering sources.
// Cache TTL: 5 minutes.

import Foundation

actor RSSService {
    static let shared = RSSService()
    private init() {}

    // MARK: - Cache

    private struct CacheEntry {
        let items: [NewsItem]
        let timestamp: Date
    }
    private var cache: [String: CacheEntry] = [:]

    // MARK: - Public API

    /// Fetch all configured feeds and return merged, date-sorted results.
    func fetchAll() async -> [NewsItem] {
        var all: [NewsItem] = []
        await withTaskGroup(of: [NewsItem].self) { group in
            for feed in NewsFeeds.allFeeds {
                group.addTask { await self.fetchFeed(feed) }
            }
            for await items in group { all.append(contentsOf: items) }
        }
        // Deduplicate by URL, sort newest first
        var seen = Set<String>()
        return all
            .filter { seen.insert($0.url).inserted }
            .sorted { $0.publishedAt > $1.publishedAt }
    }

    /// Fetch a single feed, returning cached results if still fresh.
    func fetchFeed(_ feed: NewsFeed) async -> [NewsItem] {
        let ttl = AppConstants.Cache.news
        if let entry = cache[feed.url],
           Date().timeIntervalSince(entry.timestamp) < ttl {
            return entry.items
        }

        guard let url = URL(string: feed.url) else { return [] }

        do {
            var request = URLRequest(url: url, timeoutInterval: 15)
            request.setValue("SituationMonitor/1.0 tvOS", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await URLSession.shared.data(for: request)

            // Accept 200 and 304
            if let http = response as? HTTPURLResponse,
               http.statusCode != 200 && http.statusCode != 304 {
                return cache[feed.url]?.items ?? []
            }

            let items = RSSParser.parse(data: data, feed: feed)
            cache[feed.url] = CacheEntry(items: items, timestamp: Date())
            return items

        } catch {
            // Return stale cache on network error
            return cache[feed.url]?.items ?? []
        }
    }

    func invalidateCache() {
        cache.removeAll()
    }
}
