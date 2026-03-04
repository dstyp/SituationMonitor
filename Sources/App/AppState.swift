// AppState.swift
// Situation Monitor — shared observable application state
//
// Held at the app level and injected via the Observation environment.
// Coordinates refresh cycles and tracks global refresh state.

import Foundation
import Observation

@MainActor
@Observable
final class AppState {

    // MARK: - Tab Selection

    enum Tab: String, CaseIterable {
        case dashboard    = "Dashboard"
        case intelligence = "Intelligence"
        case liveTV       = "Live TV"
        case map          = "Map"
        case markets      = "Markets"
        case settings     = "Settings"
    }

    var selectedTab: Tab = .dashboard

    // MARK: - Global Refresh

    var isRefreshing = false
    var lastRefresh: Date?
    var refreshSequence = 0

    @ObservationIgnored
    private var refreshTimer: Timer?

    init() { startTimer() }

    deinit { refreshTimer?.invalidate() }

    func startTimer() {
        refreshTimer = Timer.scheduledTimer(
            withTimeInterval: AppConstants.refreshInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.fireRefresh()
            }
        }
    }

    func manualRefresh() {
        fireRefresh()
    }

    private func fireRefresh() {
        isRefreshing = true
        refreshSequence += 1
        lastRefresh = Date()
        isRefreshing = false
    }
}
