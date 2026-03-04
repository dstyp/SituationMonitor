// ChannelService.swift
// SituationMonitor — YouTube live stream resolution
//
// For YouTube channels without a public HLS stream, we resolve the
// current live video ID by fetching the channel's /live page and
// extracting the videoId from the embedded JSON.
//
// No YouTube Data API key needed — uses the same technique as
// the situationmonitor web app.

import Foundation

actor ChannelService {
    static let shared = ChannelService()
    private init() {}

    private struct CacheEntry {
        let videoId: String
        let timestamp: Date
    }
    private var cache: [String: CacheEntry] = [:]

    // MARK: - Public API

    /// Resolve a YouTube channel handle to its current live video ID.
    /// Returns nil if the channel is not currently live.
    func resolveYouTubeLiveId(handle: String) async -> String? {
        let key = handle.lowercased()

        if let entry = cache[key],
           Date().timeIntervalSince(entry.timestamp) < AppConstants.Cache.youtubeId {
            return entry.videoId
        }

        let cleanHandle = handle.hasPrefix("@") ? handle : "@\(handle)"
        let urlString   = "https://www.youtube.com/\(cleanHandle)/live"

        guard let url = URL(string: urlString) else { return nil }

        do {
            var request = URLRequest(url: url, timeoutInterval: 10)
            // Use a desktop User-Agent to get full HTML (not mobile stripped version)
            request.setValue(
                "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15",
                forHTTPHeaderField: "User-Agent"
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) else { return nil }

            if let videoId = extractVideoId(from: html) {
                cache[key] = CacheEntry(videoId: videoId, timestamp: Date())
                return videoId
            }
        } catch { }

        return nil
    }

    // MARK: - Private

    /// Extract videoId from YouTube's embedded page JSON
    private func extractVideoId(from html: String) -> String? {
        // YouTube embeds video data as JSON in the page
        let patterns: [String] = [
            #""videoId"\s*:\s*"([A-Za-z0-9_-]{11})""#,
            #"watch\?v=([A-Za-z0-9_-]{11})"#,
            #"/embed/([A-Za-z0-9_-]{11})"#,
        ]
        for pattern in patterns {
            guard let range = html.range(of: pattern, options: .regularExpression) else { continue }
            let match = String(html[range])
            // Extract just the 11-char ID
            if let idRange = match.range(of: #"[A-Za-z0-9_-]{11}"#, options: .regularExpression) {
                let candidate = String(match[idRange])
                // Filter out known non-video strings that happen to be 11 chars
                if !["undefinedund", "PlayerCreate"].contains(candidate) {
                    return candidate
                }
            }
        }
        return nil
    }
}
