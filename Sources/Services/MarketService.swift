// MarketService.swift
// SituationMonitor — cryptocurrency market data via CoinGecko
//
// CoinGecko's public API requires no API key and supports ~30 req/min.
// Upgrade path: user adds a CoinGecko Pro key in Settings for higher limits.

import Foundation

actor MarketService {
    static let shared = MarketService()
    private init() {}

    private var cryptoCache: (items: [MarketItem], timestamp: Date)?

    // Default coins tracked (expandable via Settings in future)
    private let defaultCoinIds = [
        "bitcoin", "ethereum", "solana", "ripple", "cardano",
        "avalanche-2", "polkadot", "chainlink", "dogecoin", "litecoin",
    ]

    // MARK: - Public API

    func fetchCrypto() async -> [MarketItem] {
        if let c = cryptoCache,
           Date().timeIntervalSince(c.timestamp) < AppConstants.Cache.market {
            return c.items
        }

        let ids = defaultCoinIds.joined(separator: ",")
        let urlString = "\(AppConstants.API.coinGecko)/coins/markets"
            + "?vs_currency=usd"
            + "&ids=\(ids)"
            + "&order=market_cap_desc"
            + "&per_page=\(defaultCoinIds.count)"
            + "&sparkline=false"
            + "&price_change_percentage=24h"

        guard let url = URL(string: urlString) else { return [] }

        do {
            var request = URLRequest(url: url, timeoutInterval: 15)
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setValue("SituationMonitor/1.0 tvOS", forHTTPHeaderField: "User-Agent")

            let (data, response) = try await URLSession.shared.data(for: request)

            // CoinGecko returns 429 when rate-limited — return stale cache
            if let http = response as? HTTPURLResponse, http.statusCode == 429 {
                return cryptoCache?.items ?? []
            }

            let decoder = JSONDecoder()
            let items = try decoder.decode([MarketItem].self, from: data)
            cryptoCache = (items, Date())
            return items

        } catch {
            return cryptoCache?.items ?? []
        }
    }
}
