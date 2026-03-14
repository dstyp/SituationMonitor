// DashboardTopBars.swift
// SituationMonitor — two custom top bars for the Dashboard tab
//
// Bar 1 (68pt): ● WORLD LIVE  |  WORLD MONITOR + DEFCON Pizza Index  |  ⚙
// Bar 2 (52pt): time filter pills  |  UTC clock  |  📌
//
// These bars replace the system navigation bar (there is no NavigationStack
// on the Dashboard tab, so no default nav bar appears).

import SwiftUI

// MARK: - Bar 1: Branding + DEFCON Index

struct DashboardTopBar1: View {
    @Binding var timeFilter: DashboardViewModel.TimeFilter
    let defconLevel:   Int   // 1 (crisis) – 5 (peacetime)
    let defconPercent: Int   // 10 – 95
    let focusNamespace: Namespace.ID
    @Binding var mapViewMode: DashboardViewModel.MapViewMode
    @Binding var mapRegion: DashboardViewModel.MapRegion

    var body: some View {
        HStack(spacing: 0) {

            // ── Left: logo ────────────────────────────────────────────────
            logoSection
                .padding(.leading, 18)
                .frame(width: 278, alignment: .leading)

            Spacer()

            // ── Centre: title + DEFCON pizza index ───────────────────────
            centerSection
                .frame(maxWidth: .infinity)

            Spacer()

            // ── Right: tab navigation chips ───────────────────────────────
            rightSection
                .padding(.trailing, 8)
                .frame(width: 278, alignment: .trailing)
        }
        .frame(maxWidth: .infinity)
        
    }

    // MARK: Logo

    private var logoSection: some View {
        HStack(spacing: 10) {
//            // Red live indicator dot
//            Circle()
//                .fill(Color.red)
//                .frame(width: 12, height: 12)
//                .overlay(
//                    Circle()
//                        .fill(Color.red.opacity(0.3))
//                        .frame(width: 22, height: 22)
//                )
//
//            Text("WORLD")
//                .font(.system(size: 22, weight: .black, design: .monospaced))
//                .foregroundColor(.MTSPrimary)
//                .kerning(3)
//
//            // LIVE badge
//            Text("LIVE")
//                .font(.system(size: 10, weight: .bold))
//                .foregroundColor(.white)
//                .padding(.horizontal, 7)
//                .padding(.vertical, 3)
//                .background(Color.red)
//                .cornerRadius(4)
        }
    }

    // MARK: Centre — title + pizza index

    private var centerSection: some View {
        HStack(spacing: 12) {
            
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(context.date.localDisplayString)
                    .font(.system(size: 18, weight: .medium, design: .monospaced))
                    .foregroundColor(.MTSPrimary)
                    .kerning(0.5)
                    .frame(minWidth: 220)
            }
        }
    }

    // MARK: Right — tab navigation

    private var rightSection: some View {
        HStack(spacing: 0) {
            TopBarControlButton(action: {
                mapViewMode = nextMapViewMode
            }) {
                topBarMenuLabel(
                    title: "View",
                    value: mapViewMode.rawValue,
                    systemImage: "globe.americas.fill"
                )
            }

            TopBarControlButton(action: {
                mapRegion = nextMapRegion
            }) {
                topBarMenuLabel(
                    title: "Center",
                    value: mapRegion.rawValue,
                    systemImage: "location"
                )
            }

//            topNavChip(tab: .intelligence, icon: "newspaper.fill",             label: "Intel", prefersDefaultFocus: true)
//            topNavChip(tab: .liveTV,       icon: "tv.fill",                    label: "TV")
//            topNavChip(tab: .map,          icon: "map.fill",                   label: "Map")
//            topNavChip(tab: .markets,      icon: "chart.line.uptrend.xyaxis",  label: "Markets")
            topNavChip(tab: .settings,     icon: "gear",                       label: "Settings")
        }
    }

    private func topNavChip(
        tab: AppState.Tab,
        icon: String,
        label: String,
        prefersDefaultFocus: Bool = false
    ) -> some View {
        TopNavChip(
            tab: tab,
            icon: icon,
            label: label,
            focusNamespace: focusNamespace,
            prefersDefaultFocus: prefersDefaultFocus
        )
    }

    // MARK: Helpers

    private func topBarMenuLabel(title: String, value: String, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
            VStack(alignment: .leading, spacing: 1) {
                Text(title.uppercased())
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.MTSSecondary)
                Text(value)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.MTSPrimary)
            }
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.MTSSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.MTSSurface.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var nextMapViewMode: DashboardViewModel.MapViewMode {
        switch mapViewMode {
        case .globe:
            return .drawn
        case .drawn:
            return .globe
        }
    }

    private var nextMapRegion: DashboardViewModel.MapRegion {
        let allRegions = DashboardViewModel.MapRegion.allCases
        guard let currentIndex = allRegions.firstIndex(of: mapRegion) else {
            return .global
        }

        let nextIndex = allRegions.index(after: currentIndex)
        return nextIndex == allRegions.endIndex ? allRegions[allRegions.startIndex] : allRegions[nextIndex]
    }
}

// MARK: - Bar 2: Time Filter + Local Clock

struct DashboardTopBar2: View {

    @Binding var timeFilter: DashboardViewModel.TimeFilter

    var body: some View {
        HStack(spacing: 0) {

            // ── Left: time filter pills ───────────────────────────────────
            HStack(spacing: 6) {
                ForEach(DashboardViewModel.TimeFilter.allCases) { filter in
                    FilterPill(filter: filter, selected: filter == timeFilter) {
                        timeFilter = filter
                    }
                }
            }
            .padding(.leading, 12)

            Spacer()

            // ── Centre: live local clock ──────────────────────────────────
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(context.date.localDisplayString)
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundColor(.MTSPrimary)
                    .kerning(0.5)
            }

            Spacer()

            // ── Right: map controls ───────────────────────────────────────
            HStack(spacing: 20) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 16))
                    .foregroundColor(.MTSSecondary)
                Image(systemName: "circle.lefthalf.filled")
                    .font(.system(size: 16))
                    .foregroundColor(.MTSSecondary)
            }
            .padding(.trailing, 12)
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.MTSBorder)
                .frame(height: 1)
        }
    }
}

// MARK: - Filter Pill Button

private struct FilterPill: View {

    let filter:   DashboardViewModel.TimeFilter
    let selected: Bool
    let action:   () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            Text(filter.rawValue)
                .font(.system(size: 13, weight: selected ? .semibold : .regular, design: .monospaced))
                .foregroundColor(selected ? .white : .MTSSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(selected ? Color.MTSAccent : Color.MTSSurface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isFocused ? Color.MTSAccent : Color.clear, lineWidth: 2)
                )
                .scaleEffect(isFocused ? 1.06 : 1.0)
                .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
    }
}

// MARK: - Top Nav Chip (used in DashboardTopBar1 right section)

private struct TopBarControlButton<Label: View>: View {

    let action: () -> Void
    @ViewBuilder let label: () -> Label

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            label()
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(isFocused ? Color.MTSAccent.opacity(0.7) : Color.clear, lineWidth: 1.25)
                )
                .scaleEffect(isFocused ? 1.04 : 1.0)
                .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .focusEffectDisabled()
    }
}

private struct TopNavChip: View {

    let tab:   AppState.Tab
    let icon:  String
    let label: String
    let focusNamespace: Namespace.ID
    let prefersDefaultFocus: Bool

    @Environment(AppState.self) private var appState
    @FocusState private var isFocused: Bool

    var body: some View {
        Button { appState.selectedTab = tab } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(isFocused ? .MTSPrimary : .MTSSecondary)
                Text(label)
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(isFocused ? .MTSPrimary : .MTSSecondary)
                    .kerning(0.5)
            }
            .frame(width: 48, height: 48)
            .background(isFocused ? Color.MTSAccent.opacity(0.15) : Color.clear)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isFocused ? Color.MTSAccent : Color.clear, lineWidth: 1.5)
            )
            .scaleEffect(isFocused ? 1.08 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .focusEffectDisabled()
        #if os(tvOS)
        .prefersDefaultFocus(prefersDefaultFocus, in: focusNamespace)
        #endif
    }
}
