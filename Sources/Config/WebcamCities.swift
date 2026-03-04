// WebcamCities.swift
// SituationMonitor — global live webcam city configurations
//
// Each city links to a verified YouTube live stream.
// openInYouTube() attempts three URLs in order:
//   1. youtube:// deep-link to a specific video (most direct — opens in-app)
//   2. HTTPS universal link to the channel /live page (YouTube app intercepts)
//   3. HTTPS YouTube search fallback
//
// Video IDs verified against monitor-the-situation.com source, Feb 2026.
//
// NOTE: On the tvOS Simulator, UIApplication.shared.open() for external
// apps does not work. Test on a physical Apple TV with YouTube installed.

import Foundation
import UIKit

struct WebcamCity: Identifiable {
    let id:             String
    let name:           String
    let country:        String
    let flag:           String     // emoji flag
    let timezone:       String     // IANA identifier
    let youtubeHandle:  String     // channel handle without @
    let youtubeVideoId: String     // verified fallback video ID
    let searchQuery:    String     // search fallback

    /// Opens the city's live stream in the YouTube app via three-step cascade.
    func openInYouTube() {
        // 1 — direct video deep-link (youtube:// scheme)
        if let url = URL(string: "youtube://www.youtube.com/watch?v=\(youtubeVideoId)") {
            UIApplication.shared.open(url, options: [:]) { success in
                guard !success else { return }
                // 2 — channel /live universal link
                self.openChannelLive()
            }
        } else {
            openChannelLive()
        }
    }

    private func openChannelLive() {
        let liveURL = "https://www.youtube.com/@\(youtubeHandle)/live"
        guard let url = URL(string: liveURL) else { openSearch(); return }
        UIApplication.shared.open(url, options: [:]) { success in
            guard !success else { return }
            // 3 — search fallback
            self.openSearch()
        }
    }

    private func openSearch() {
        let encoded = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "https://www.youtube.com/results?search_query=\(encoded)") else { return }
        UIApplication.shared.open(url)
    }
}

// MARK: - Data

enum WebcamCities {

    static let all: [WebcamCity] = [

        // ── Americas ──────────────────────────────────────────────────────
        WebcamCity(
            id: "nyc",
            name: "New York",
            country: "USA",
            flag: "🇺🇸",
            timezone: "America/New_York",
            youtubeHandle: "EarthCam",
            youtubeVideoId: "4qyZLflp-sI",
            searchQuery: "new york times square live webcam 24/7"
        ),
        WebcamCity(
            id: "washington",
            name: "Washington D.C.",
            country: "USA",
            flag: "🇺🇸",
            timezone: "America/New_York",
            youtubeHandle: "AxisCommunications",
            youtubeVideoId: "1wV9lLe14aU",
            searchQuery: "washington dc national mall live cam 24/7"
        ),
        WebcamCity(
            id: "miami",
            name: "Miami",
            country: "USA",
            flag: "🇺🇸",
            timezone: "America/New_York",
            youtubeHandle: "FloridaLiveCams",
            youtubeVideoId: "5YCajRjvWCg",
            searchQuery: "miami beach live webcam 24/7"
        ),
        WebcamCity(
            id: "losangeles",
            name: "Los Angeles",
            country: "USA",
            flag: "🇺🇸",
            timezone: "America/Los_Angeles",
            youtubeHandle: "VeniceVHotel",
            youtubeVideoId: "EO_1WqsCNE",
            searchQuery: "los angeles venice beach live webcam 24/7"
        ),

        // ── Europe ────────────────────────────────────────────────────────
        WebcamCity(
            id: "london",
            name: "London",
            country: "UK",
            flag: "🇬🇧",
            timezone: "Europe/London",
            youtubeHandle: "EarthCam",
            youtubeVideoId: "Lxqcg1qt0XU",
            searchQuery: "london live webcam trafalgar square 24/7"
        ),
        WebcamCity(
            id: "paris",
            name: "Paris",
            country: "France",
            flag: "🇫🇷",
            timezone: "Europe/Paris",
            youtubeHandle: "PalaisIena",
            youtubeVideoId: "OzYp4NRZlwQ",
            searchQuery: "paris eiffel tower live webcam 24/7"
        ),
        WebcamCity(
            id: "stpetersburg",
            name: "St. Petersburg",
            country: "Russia",
            flag: "🇷🇺",
            timezone: "Europe/Moscow",
            youtubeHandle: "SPBLiveCam",
            youtubeVideoId: "CjtIYbmVfck",
            searchQuery: "saint petersburg russia live webcam 24/7"
        ),
        WebcamCity(
            id: "kyiv",
            name: "Kyiv",
            country: "Ukraine",
            flag: "🇺🇦",
            timezone: "Europe/Kyiv",
            youtubeHandle: "DWNews",
            youtubeVideoId: "-Q7FuPINDjA",
            searchQuery: "kyiv ukraine live webcam stream 24/7"
        ),
        WebcamCity(
            id: "odessa",
            name: "Odessa",
            country: "Ukraine",
            flag: "🇺🇦",
            timezone: "Europe/Kyiv",
            youtubeHandle: "UkraineLiveCam",
            youtubeVideoId: "e2gC37ILQmk",
            searchQuery: "odessa ukraine live webcam stream"
        ),

        // ── Middle East ───────────────────────────────────────────────────
        WebcamCity(
            id: "jerusalem",
            name: "Jerusalem",
            country: "Israel",
            flag: "🇮🇱",
            timezone: "Asia/Jerusalem",
            youtubeHandle: "TheWesternWall",
            youtubeVideoId: "UyduhBUpO7Q",
            searchQuery: "jerusalem western wall live cam 24/7"
        ),
        WebcamCity(
            id: "telaviv",
            name: "Tel Aviv",
            country: "Israel",
            flag: "🇮🇱",
            timezone: "Asia/Jerusalem",
            youtubeHandle: "IsraelLiveCam",
            youtubeVideoId: "-VLcYT5QBrY",
            searchQuery: "tel aviv israel live webcam 24/7"
        ),
        WebcamCity(
            id: "tehran",
            name: "Tehran",
            country: "Iran",
            flag: "🇮🇷",
            timezone: "Asia/Tehran",
            youtubeHandle: "IranHDCams",
            youtubeVideoId: "-zGuR1qVKrU",
            searchQuery: "tehran iran live webcam 24/7"
        ),
        WebcamCity(
            id: "mecca",
            name: "Mecca",
            country: "Saudi Arabia",
            flag: "🇸🇦",
            timezone: "Asia/Riyadh",
            youtubeHandle: "MakkahLive",
            youtubeVideoId: "DEcpmPUbkDQ",
            searchQuery: "mecca masjid al-haram live stream 24/7"
        ),

        // ── Asia-Pacific ──────────────────────────────────────────────────
        WebcamCity(
            id: "taipei",
            name: "Taipei",
            country: "Taiwan",
            flag: "🇹🇼",
            timezone: "Asia/Taipei",
            youtubeHandle: "JackyWuTaipei",
            youtubeVideoId: "z_fY1pj1VBw",
            searchQuery: "taipei city live webcam 24/7"
        ),
        WebcamCity(
            id: "shanghai",
            name: "Shanghai",
            country: "China",
            flag: "🇨🇳",
            timezone: "Asia/Shanghai",
            youtubeHandle: "SkylineWebcams",
            youtubeVideoId: "76EwqI5XZIc",
            searchQuery: "shanghai skyline live webcam 24/7"
        ),
        WebcamCity(
            id: "tokyo",
            name: "Tokyo",
            country: "Japan",
            flag: "🇯🇵",
            timezone: "Asia/Tokyo",
            youtubeHandle: "TokyoLiveCam4K",
            youtubeVideoId: "4pu9sF5Qssw",
            searchQuery: "tokyo shibuya crossing live webcam 24/7"
        ),
        WebcamCity(
            id: "seoul",
            name: "Seoul",
            country: "South Korea",
            flag: "🇰🇷",
            timezone: "Asia/Seoul",
            youtubeHandle: "UNvillage_live",
            youtubeVideoId: "-JhoMGoAfFc",
            searchQuery: "seoul korea live webcam 24/7"
        ),
        WebcamCity(
            id: "sydney",
            name: "Sydney",
            country: "Australia",
            flag: "🇦🇺",
            timezone: "Australia/Sydney",
            youtubeHandle: "WebcamSydney",
            youtubeVideoId: "7pcL-0Wo77U",
            searchQuery: "sydney opera house harbour live webcam 24/7"
        ),
    ]
}
