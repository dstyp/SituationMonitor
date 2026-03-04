// MarketsView.swift
// SituationMonitor — cryptocurrency market data
//
// Data source: CoinGecko public API — no key required, ~30 req/min.
// Phase 2: add Finnhub stock indices + FRED economic indicators (user keys).

import SwiftUI
import Observation

struct MarketsView: View {

    @State private var vm = MarketsViewModel()
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            Group {
                if vm.items.isEmpty && vm.isLoading {
                    loadingView
                } else if vm.items.isEmpty {
                    emptyView
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 48) {
                            cryptoGrid
                            marketNote
                        }
                        .padding(.horizontal, 60)
                        .padding(.vertical, 40)
                    }
                }
            }
            .background(Color.MTSBackground)
            .navigationTitle("Markets")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if let updated = vm.lastUpdated {
                        Text("Updated \(updated.relativeString)")
                            .font(.caption)
                            .foregroundColor(.MTSSecondary)
                    }
                }
            }
        }
        .task(id: appState.refreshSequence) {
            await vm.load()
        }
    }

    // MARK: - Subviews

    private var cryptoGrid: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(title: "Cryptocurrency", image: "bitcoinsign.circle.fill",
                          subtitle: "Live prices via CoinGecko", isLoading: vm.isLoading)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                ],
                spacing: 20
            ) {
                ForEach(vm.items) { item in
                    MarketCardView(item: item)
                }
            }
        }
    }

    private var marketNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .foregroundColor(.MTSSecondary)
            Text("Add a Finnhub API key in Settings to unlock global stock indices and forex data.")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .padding(20)
        .background(Color.MTSSurface)
        .cornerRadius(12)
    }

    private var loadingView: some View {
        VStack(spacing: 24) {
            ProgressView().scaleEffect(2.5).tint(.MTSAccent)
            Text("Loading market data…")
                .font(.title3)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.line.downtrend.xyaxis")
                .font(.system(size: 64))
                .foregroundColor(.MTSSecondary)
            Text("Market data unavailable")
                .font(.title2)
                .foregroundColor(.MTSPrimary)
            Text("Check your network connection")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Section Header

private struct SectionHeader: View {
    let title: String
    let image: String
    let subtitle: String
    let isLoading: Bool

    var body: some View {
        HStack {
            Label(title, systemImage: image)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.MTSPrimary)
            Spacer()
            if isLoading {
                ProgressView().tint(.MTSAccent)
            } else {
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }
        }
    }
}

// MARK: - Market Card

struct MarketCardView: View {

    let item: MarketItem
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Symbol + direction arrow
            HStack(alignment: .top) {
                Text(item.symbol.uppercased())
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.MTSPrimary)
                Spacer()
                Image(systemName: item.isPositive ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                    .font(.caption)
                    .foregroundColor(item.isPositive ? .green : .red)
            }

            // Full name
            Text(item.name)
                .font(.callout)
                .foregroundColor(.MTSSecondary)
                .lineLimit(1)

            Spacer(minLength: 8)

            // Price
            Text(item.currentPrice.currencyString)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.MTSPrimary)
                .monospacedDigit()

            // 24h change
            Text("\(item.isPositive ? "+" : "")\(String(format: "%.2f", item.priceChangePercentage24h))%")
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundColor(item.isPositive ? .green : .red)
                .monospacedDigit()

            // Market cap
            Text("MCap \(item.marketCap.compactString)")
                .font(.caption2)
                .foregroundColor(.MTSSecondary)
        }
        .padding(20)
        .frame(minHeight: 180, alignment: .topLeading)
        .background(Color.MTSSurface)
        .cornerRadius(16)
        .MTSCardFocus(isFocused)
        .focusable()
        .focused($isFocused)
    }
}

// MARK: - View Model

@MainActor
@Observable
final class MarketsViewModel {

    var items: [MarketItem] = []
    var isLoading = false
    var lastUpdated: Date?

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        items       = await MarketService.shared.fetchCrypto()
        lastUpdated = Date()
    }
}
