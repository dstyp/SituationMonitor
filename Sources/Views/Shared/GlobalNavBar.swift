// GlobalNavBar.swift
// SituationMonitor — custom navigation bar for non-Dashboard tabs
//
// Replaces the native tvOS TabView tab bar. Shown at the top of every
// tab except Dashboard (which has its own two custom bars).
//
// The user navigates here with the D-pad and selects tabs via Select/OK.
// The current tab is underlined with the accent colour.

import SwiftUI

struct GlobalNavBar: View {

    @Environment(AppState.self) private var appState

    private struct NavEntry {
        let tab:   AppState.Tab
        let label: String
        let icon:  String
    }

    private let entries: [NavEntry] = [
        .init(tab: .dashboard,    label: "Dashboard",    icon: "globe.americas.fill"),
        .init(tab: .intelligence, label: "Intelligence", icon: "newspaper.fill"),
        .init(tab: .liveTV,       label: "Live TV",      icon: "tv.fill"),
        .init(tab: .map,          label: "Map",          icon: "map.fill"),
        .init(tab: .markets,      label: "Markets",      icon: "chart.line.uptrend.xyaxis"),
        .init(tab: .settings,     label: "Settings",     icon: "gear"),
    ]

    var body: some View {
        HStack(spacing: 0) {

            // ── Logo / home ───────────────────────────────────────────────
            Button { appState.selectedTab = .dashboard } label: {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                    Text("SITUATIONMONITOR")
                        .font(.system(size: 13, weight: .black, design: .monospaced))
                        .foregroundColor(.MTSPrimary)
                        .kerning(2)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

            Rectangle()
                .fill(Color.MTSBorder)
                .frame(width: 1, height: 22)
                .padding(.horizontal, 4)

            // ── Tab buttons ───────────────────────────────────────────────
            ForEach(entries, id: \.tab.rawValue) { entry in
                NavTabButton(
                    tab:      entry.tab,
                    label:    entry.label,
                    icon:     entry.icon
                )
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(Color.MTSSurface)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.MTSBorder).frame(height: 1)
        }
    }
}

// MARK: - Individual Tab Button

private struct NavTabButton: View {

    let tab:   AppState.Tab
    let label: String
    let icon:  String

    @Environment(AppState.self) private var appState
    @FocusState private var isFocused: Bool

    private var isSelected: Bool { appState.selectedTab == tab }

    var body: some View {
        Button { appState.selectedTab = tab } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(label)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .MTSPrimary : .MTSSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                isSelected ? Color.MTSAccent.opacity(0.12) : (isFocused ? Color.MTSSurface : Color.clear)
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isSelected ? Color.MTSAccent : Color.clear)
                    .frame(height: 2)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isFocused ? Color.MTSAccent.opacity(0.6) : Color.clear, lineWidth: 1.5)
                    .padding(.horizontal, 2)
            )
            .scaleEffect(isFocused ? 1.04 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
    }
}
