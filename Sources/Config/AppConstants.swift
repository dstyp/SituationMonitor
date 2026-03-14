// AppConstants.swift
// SituationMonitor — global constants

import Foundation
import SwiftUI

enum AppConstants {

    static let appName        = "SituationMonitor"
    static let appVersion     = "1.0.0"

    #if os(tvOS)
    static let platformName   = "tvOS"
    #elseif os(iOS)
    static let platformName   = "iPadOS"
    #else
    static let platformName   = "Unknown"
    #endif

    // How often the data auto-refreshes (seconds).
    // TV is passive — 5 min is plenty.
    static let refreshInterval: TimeInterval = 5 * 60

    // MARK: - Free API Endpoints (no key required)

    enum API {
        // USGS — significant earthquakes, past 7 days
        static let usgsSignificantWeek = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/significant_week.geojson"
        // USGS — all M2.5+ earthquakes, past day (more events)
        static let usgsAllDay          = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson"
        // NASA EONET — active natural events
        static let nasaEonet           = "https://eonet.gsfc.nasa.gov/api/v3/events?status=open&limit=50"
        // Open-Meteo — no key needed
        static let openMeteo           = "https://api.open-meteo.com/v1/forecast"
        // CoinGecko public — no key needed (rate limited ~30 req/min)
        static let coinGecko           = "https://api.coingecko.com/api/v3"
        // OpenSky — free, rate limited (anonymous: 400 req/day)
        static let openSky             = "https://opensky-network.org/api/states/all"
        // Situation Monitor — curated global event feed
        static let situationEvents     = "https://monitor-the-situation.com/api/events"
        // Groq — user-provided key, 14k req/day free
        static let groq                = "https://api.groq.com/openai/v1/chat/completions"
    }

    // MARK: - Cache Durations

    enum Cache {
        static let news:        TimeInterval = 5  * 60
        static let earthquakes: TimeInterval = 10 * 60
        static let market:      TimeInterval = 5  * 60
        static let youtubeId:   TimeInterval = 5  * 60
    }

    // MARK: - UserDefaults Keys (non-sensitive prefs only)

    enum Defaults {
        static let selectedCategory = "wm.selectedCategory"
        static let autoPlayVideo    = "wm.autoPlayVideo"
        static let preferHLS        = "wm.preferHLS"
        static let defaultTab       = "wm.defaultTab"
    }

    // MARK: - Groq Model

    static let groqModel = "llama-3.1-8b-instant"

    // MARK: - Dashboard Typography
    // Centralized fixed-size fonts for the dense dashboard layout.
    // tvOS Dynamic Type styles are too large for this UI, so we use
    // fixed sizes with correct hierarchy. Adjust these constants to
    // rescale the entire dashboard uniformly.

    enum DashboardType {
        static let title        = Font.system(size: 16, weight: .semibold)
        static let badge        = Font.system(size: 11, weight: .medium)
        static let severity     = Font.system(size: 11, weight: .medium)
        static let meta         = Font.system(size: 12, weight: .medium, design: .monospaced)
        static let location     = Font.system(size: 11, weight: .medium)
        static let sectionLabel = Font.system(size: 11, weight: .bold).monospaced()
        static let sectionCount = Font.system(size: 12, weight: .regular)
        static let filterTag    = Font.system(size: 11, weight: .semibold)
    }
}
