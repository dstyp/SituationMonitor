// MarketItem.swift
// SituationMonitor — cryptocurrency / market data model (CoinGecko)

import Foundation

struct MarketItem: Identifiable, Codable {
    let id: String
    let symbol: String
    let name: String
    let currentPrice: Double
    let priceChangePercentage24h: Double
    let marketCap: Double
    let totalVolume: Double
    let image: String           // URL string for coin logo

    var isPositive: Bool { priceChangePercentage24h >= 0 }

    enum CodingKeys: String, CodingKey {
        case id
        case symbol
        case name
        case currentPrice             = "current_price"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCap                = "market_cap"
        case totalVolume              = "total_volume"
        case image
    }
}
