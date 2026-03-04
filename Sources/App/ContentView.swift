// ContentView.swift
// SituationMonitor — root content switcher
//
// Does NOT use TabView — the native tvOS tab bar is replaced by:
//   • DashboardView's own two custom top bars (on the Dashboard tab)
//   • GlobalNavBar (on all other tabs)
//
// Tab switching is driven entirely by AppState.selectedTab.

import SwiftUI

struct ContentView: View {

    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            if appState.selectedTab == .dashboard {
                // Dashboard has its own bars — no GlobalNavBar
                DashboardView()
            } else {
                // All other tabs sit below a shared custom nav bar
                VStack(spacing: 0) {
                    GlobalNavBar()
                    secondaryContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.MTSBackground)
    }

    @ViewBuilder
    private var secondaryContent: some View {
        switch appState.selectedTab {
        case .intelligence: IntelligenceFeedView()
        case .liveTV:       LiveTVView()
        case .map:          IntelMapView()
        case .markets:      MarketsView()
        case .settings:     SettingsView()
        default:            EmptyView()
        }
    }
}

#Preview {
    ContentView()
        .environment(AppState())
        .preferredColorScheme(.dark)
}
