// DashboardView.swift
// SituationMonitor — main global intelligence dashboard
//
// Layout (full content area):
//   Top 50%:  TopBar1 + TopBar2 + dark satellite map
//   Bottom 50%: Live News (38%) | Intelligence Feed (40%) | AI Insights (22%)
//
// Navigation:
//   Level 1 — D-pad moves focus between section entry buttons.
//              Each focused section shows a red border outline.
//   Level 2 — Select (Enter) enters a section; inner controls are active.
//              Menu (Back) pops back to Level 1.
//
//   Top bar buttons (TopNavChip, FilterPill) are always directly focusable.
//   Only the map and the three bottom panels use FocusableSection.
//
// All data is fetched concurrently; the dashboard auto-refreshes
// on the same 5-minute AppState timer as all other tabs.

import SwiftUI
import Observation

struct DashboardView: View {

    @State private var vm = DashboardViewModel()
    @Environment(AppState.self) private var appState
    @Namespace private var dashboardFocusNamespace

    var body: some View {
        GeometryReader { geo in
            let railWidth = sidebarWidth(for: geo.size.width)

            ZStack {
                DashboardMapSection(
                    earthquakes: vm.filteredEarthquakes,
                    situationEvents: vm.mapEvents,
                    hotspots: vm.allHotspots,
                    vehicleOverlays: vm.vehicleOverlays,
                    mapViewMode: vm.mapViewMode,
                    mapRegion: vm.mapRegion,
                    focusTarget: vm.mapFocusTarget
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 0) {
                    topBar
                        .padding()
                    
                    
                    HStack(spacing: 24) {
                        DashboardFeedRail(
                            items: vm.headlines,
                            selectedItem: Binding(
                                get: { vm.selectedFeedItem },
                                set: { vm.selectedFeedItem = $0 }
                            ),
                            isLoading: vm.isLoading
                        )
                        .frame(width: railWidth)
                        .frame(maxHeight: .infinity)

                        GeometryReader { contentGeo in
                            VStack(spacing: 0) {
                                HStack {
                                    Spacer()
                                    mapHighlightKey
                                }
                                .padding(.top)

                                Spacer()

//                                bottomPanels(width: contentGeo.size.width)
//                                    .frame(height: contentGeo.size.height * 0.40)
//                                    .allowsHitTesting(false)
//                                    .disabled(true)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    
                    
                    bottomBar
                        .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        #if os(tvOS)
        .focusScope(dashboardFocusNamespace)
        #endif
        .task(id: appState.refreshSequence) {
            await vm.load()
        }
    }

    private var topBar: some View {
        DashboardTopBar1(
            timeFilter: Binding(
                get: { vm.timeFilter },
                set: { vm.timeFilter = $0 }
            ),
            defconLevel: vm.defconLevel,
            defconPercent: vm.defconPercent,
            focusNamespace: dashboardFocusNamespace,
            mapViewMode: Binding(
                get: { vm.mapViewMode },
                set: { vm.mapViewMode = $0 }
            ),
            mapRegion: Binding(
                get: { vm.mapRegion },
                set: { vm.mapRegion = $0 }
            )
        )
        .frame(height: 68)
        .padding(.horizontal)
        .background(Color.black.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 26, style: .continuous))
        .focusEffectDisabled()
    }

    private var bottomBar: some View {
        DashboardBottomBar()
            .frame(height: 68)
            .padding(.horizontal)
            .background(Color.black.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .glassEffect(.clear, in: .rect(cornerRadius: 26, style: .continuous))
            .focusEffectDisabled()
    }

    private var mapHighlightKey: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("KEY")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.MTSSecondary)
                .kerning(1.0)

            keyRow(color: Color(hex: "#ff4444"), label: "Conflict")
            keyRow(color: Color(hex: "#ff8c00"), label: "Military")
            keyRow(color: Color(hex: "#3d8bfe"), label: "Strategic")
            keyRow(color: Color(hex: "#a855f7"), label: "Nuclear")
            keyRow(color: Color(hex: "#22c55e"), label: "Economic")
            keyRow(color: Color(hex: "#ef4444"), label: "S5 Event")
            keyRow(color: Color(hex: "#14b8a6"), label: "Naval / Aid")
            keyRow(color: Color(hex: "#f59e0b"), label: "In the News")
        }
        .padding()
        .background(Color.black.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 20, style: .continuous))
        .allowsHitTesting(false)
    }

    private func keyRow(color: Color, label: String) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.MTSPrimary)
        }
    }
    
    private func sidebarWidth(for totalWidth: CGFloat) -> CGFloat {
        min(max(totalWidth * 0.18, 260), 360)
    }

    private func bottomPanels(width: CGFloat) -> some View {
        let panelSpacing: CGFloat = 18
        let availableWidth = max(width - (panelSpacing * 2), 0)
        let liveNewsWidth = availableWidth * 0.38
        let intelligenceWidth = availableWidth * 0.40
        let insightsWidth = max(availableWidth - liveNewsWidth - intelligenceWidth, 0)

        return GlassEffectContainer(spacing: 28) {
            HStack(spacing: panelSpacing) {
                
                LiveNewsMiniPanel(selectedChannel: Binding(
                    get: { vm.selectedChannel },
                    set: { vm.selectedChannel = $0 }
                ))
                .frame(width: liveNewsWidth)

                WebcamsMiniPanel(headlines: vm.headlines)
                .frame(width: intelligenceWidth)

                InsightsMiniPanel(
                    headlines: vm.topHeadlines,
                    posture: vm.regionalPosture
                )
                .frame(width: insightsWidth)
            }
        }
    }
}

private struct DashboardFeedRail: View {
    let items: [NewsItem]
    @Binding var selectedItem: NewsItem?
    let isLoading: Bool
    @State private var selectedTag: RailTag = .all

    @Environment(\.openURL) private var openURL
    @FocusState private var focusedItemID: String?

    private enum RailTag: String, CaseIterable, Identifiable {
        case all
        case conflict
        case political
        case humanitarian
        case economic
        case disaster

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return "All"
            case .conflict: return "Conflict"
            case .political: return "Politics"
            case .humanitarian: return "Humanitarian"
            case .economic: return "Economic"
            case .disaster: return "Disaster"
            }
        }

        var category: FeedCategory? {
            switch self {
            case .all: return nil
            case .conflict: return .conflict
            case .political: return .political
            case .humanitarian: return .humanitarian
            case .economic: return .economic
            case .disaster: return .disaster
            }
        }

        var color: Color {
            category?.color ?? .MTSAccent
        }
    }

    private var filteredItems: [NewsItem] {
        guard let category = selectedTag.category else { return items }
        return items.filter { $0.category == category }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            railHeader

            if items.isEmpty && isLoading {
                VStack(spacing: 14) {
                    ProgressView()
                        .tint(.MTSAccent)
                    Text("Loading feed…")
                        .font(.callout)
                        .foregroundColor(.MTSSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredItems.isEmpty {
                VStack(spacing: 14) {
                    Image(systemName: "newspaper")
                        .font(.system(size: 34))
                        .foregroundColor(.MTSSecondary)
                    Text("No items for \(selectedTag.title)")
                        .font(.callout)
                        .foregroundColor(.MTSSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredItems) { item in
                            Button {
                                openItem(item)
                            } label: {
                                DashboardFeedRow(
                                    item: item,
                                    isFocused: focusedItemID == item.id,
                                    isSelected: selectedItem?.id == item.id
                                )
                            }
                            .buttonStyle(.plain)
                            .focusEffectDisabled()
                            .focused($focusedItemID, equals: item.id)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(.clear)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 26, style: .continuous))
        .task(id: filteredItems.first?.id) {
            syncSelectionForCurrentFilter()
        }
        .onChange(of: selectedTag) { _, _ in
            syncSelectionForCurrentFilter()
        }
        .onChange(of: items) { _, _ in
            syncSelectionForCurrentFilter()
        }
        .onChange(of: focusedItemID) { _, newValue in
            guard let newValue,
                  let focusedItem = filteredItems.first(where: { $0.id == newValue })
            else { return }
            selectedItem = focusedItem
        }
    }

    private func syncSelectionForCurrentFilter() {
        guard let first = filteredItems.first else {
            selectedItem = nil
            focusedItemID = nil
            return
        }

        selectedItem = selectedItem.flatMap { current in
            filteredItems.first(where: { $0.id == current.id })
        } ?? first

        focusedItemID = selectedItem?.id ?? first.id
    }

    private var railHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("FEED")
                    .font(AppConstants.DashboardType.sectionLabel)
                    .foregroundColor(.white)

                Spacer()

                Text("\(filteredItems.count)")
                    .font(AppConstants.DashboardType.sectionCount)
                    .foregroundColor(.white.opacity(0.6))
                    .monospacedDigit()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(RailTag.allCases) { tag in
                        Button {
                            selectedTag = tag
                        } label: {
                            Text(tag.title)
                                .font(AppConstants.DashboardType.filterTag)
                                .foregroundColor(selectedTag == tag ? tag.color : tag.color.opacity(0.92))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(selectedTag == tag ? tag.color.opacity(0.24) : tag.color.opacity(0.10))
                                )
                                .overlay {
                                    Capsule(style: .continuous)
                                        .stroke(tag.color.opacity(selectedTag == tag ? 0.45 : 0.20), lineWidth: 0.8)
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    Color.red.opacity(0.18),
                    Color.black.opacity(0.01)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 1)
        }
    }

    private var railBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "#111722"),
                    Color(hex: "#090d13")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            HStack(spacing: 0) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.red.opacity(0.9),
                                Color.red.opacity(0.15)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3)
                Spacer()
            }
        }
    }

    private func openItem(_ item: NewsItem) {
        selectedItem = item
        guard let url = URL(string: item.url) else { return }
        openURL(url)
    }
}

private struct DashboardFeedRow: View {
    let item: NewsItem
    let isFocused: Bool
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                categoryBadge

                Spacer(minLength: 8)

                Text(item.publishedAt.relativeString)
                    .font(AppConstants.DashboardType.meta)
                    .foregroundColor(.white.opacity(0.56))
                    .lineLimit(1)
                    
            }

            Text(item.title)
                .font(AppConstants.DashboardType.title)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                if let severity = item.severity {
                    severityBadge(severity)
                }

                Spacer(minLength: 8)

                Text(locationText)
                    .font(AppConstants.DashboardType.location)
                    .foregroundColor(item.coordinate != nil ? .MTSAccent : .white.opacity(0.58))
                    .lineLimit(1)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.MTSSurface.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .hoverEffect(.highlight)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(borderColor, lineWidth: isFocused ? 1.4 : 1)
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }

    private var categoryBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: item.category.systemImage)
            Text(item.category.rawValue)
        }
        .font(AppConstants.DashboardType.badge)
        .imageScale(.small)
        .foregroundColor(item.category.color)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(item.category.color.opacity(0.16))
        .cornerRadius(4)
    }

    private func severityBadge(_ severity: FeedSeverity) -> some View {
        Text(severity.label)
            .font(AppConstants.DashboardType.severity)
            .foregroundColor(severity.color)
            .padding(.horizontal, 3)
            .padding(.vertical, 1)
            .background(severity.color.opacity(0.14))
            .cornerRadius(4)
    }

    private var cardBackground: some View {
        LinearGradient(
            colors: [
                Color.white.opacity(isFocused ? 0.11 : (isSelected ? 0.07 : 0.035)),
                Color.black.opacity(isFocused ? 0.10 : 0.18)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var borderColor: Color {
        if isFocused { return item.category.color }
        if isSelected { return Color.white.opacity(0.16) }
        return Color.white.opacity(0.07)
    }

    private var locationText: String {
        if let locationName = item.locationName, !locationName.isEmpty {
            return locationName
        }

        if let place = item.entities.first(where: { $0.type == .place })?.text {
            return place
        }

        return item.coordinate == nil ? "Global" : "Tagged location"
    }
}

// MARK: - View Model

@MainActor
@Observable
final class DashboardViewModel {

    var earthquakes: [EarthquakeEvent] = []
    var situationEvents: [SituationEvent] = []
    var headlines: [NewsItem] = []
    var dynamicHotspots: [MapHotspot] = []
    var selectedChannel: LiveChannel? = LiveChannels.allChannels.first
    var selectedFeedItem: NewsItem?
    var timeFilter: TimeFilter = .hour24
    var mapViewMode: MapViewMode = .globe
    var mapRegion: MapRegion = .global
    var isLoading = false
    var lastUpdated: Date?

    let vehicleOverlays = MilitaryOverlays.all

    @ObservationIgnored private let earthquakeService = EarthquakeService.shared
    @ObservationIgnored private let rssService = RSSService.shared
    @ObservationIgnored private let eventService = SituationEventService.shared
    @ObservationIgnored private let hotspotService = HotspotService.shared
    @ObservationIgnored private let aiService = AIService.shared

    enum TimeFilter: String, CaseIterable, Identifiable {
        case hour1  = "1h"
        case hour6  = "6h"
        case hour24 = "24h"
        case hour48 = "48h"
        case day7   = "7d"
        case all    = "All"

        var id: String { rawValue }

        var interval: TimeInterval? {
            switch self {
            case .hour1:  return 3_600
            case .hour6:  return 21_600
            case .hour24: return 86_400
            case .hour48: return 172_800
            case .day7:   return 604_800
            case .all:    return nil
            }
        }
    }

    enum MapViewMode: String, CaseIterable, Identifiable {
        case globe = "Globe"
        case drawn = "Drawn"

        var id: String { rawValue }
    }

    enum MapRegion: String, CaseIterable, Identifiable {
        case global = "Global"
        case europe = "Europe"
        case americas = "Americas"
        case africa = "Africa"
        case middleEast = "Middle East"
        case asia = "Asia"

        var id: String { rawValue }
    }

    var allHotspots: [MapHotspot] {
        let statics = MapHotspots.all
        let dynamic = dynamicHotspots.filter { dyn in
            !statics.contains { stat in
                let dlat = abs(dyn.coordinate.latitude  - stat.coordinate.latitude)
                let dlon = abs(dyn.coordinate.longitude - stat.coordinate.longitude)
                return dlat < 2.0 && dlon < 2.0
            }
        }
        return statics + dynamic
    }

    var filteredEarthquakes: [EarthquakeEvent] {
        guard let interval = timeFilter.interval else { return earthquakes }
        let cutoff = Date().addingTimeInterval(-interval)
        return earthquakes.filter { $0.time >= cutoff }
    }

    var mapEvents: [SituationEvent] {
        let filtered = situationEvents.filter {
            guard let interval = timeFilter.interval else { return true }
            let cutoff = Date().addingTimeInterval(-interval)
            return $0.createdAt >= cutoff
        }
        return Array(filtered.prefix(24))
    }

    var mapFocusTarget: DashboardMapFocusTarget? {
        guard let item = selectedFeedItem else { return nil }

        if let latitude = item.latitude,
           let longitude = item.longitude {
            return DashboardMapFocusTarget(
                id: item.id,
                latitude: latitude,
                longitude: longitude
            )
        }

        let candidateNames = preferredLocationNames(for: item)
        if let hotspot = matchedHotspot(for: candidateNames) {
            return DashboardMapFocusTarget(
                id: item.id,
                latitude: hotspot.coordinate.latitude,
                longitude: hotspot.coordinate.longitude
            )
        }

        return nil
    }

    var topHeadlines: [NewsItem] { Array(headlines.prefix(6)) }

    var regionalPosture: [(region: String, status: PostureStatus)] {
        let text = headlines
            .map { ($0.title + " " + $0.description).lowercased() }
            .joined(separator: " ")

        return [
            ("Europe",      postureFor(text, keywords: ["ukraine", "russia", "nato", "poland", "finland", "latvia", "estonia"])),
            ("Middle East", postureFor(text, keywords: ["gaza", "hamas", "israel", "iran", "houthi", "yemen", "hezbollah", "lebanon"])),
            ("East Asia",   postureFor(text, keywords: ["taiwan", "china", "korea", "dprk", "prc", "south china sea", "xi jinping"])),
            ("Africa",      postureFor(text, keywords: ["sudan", "sahel", "congo", "drc", "somalia", "ethiopia", "mali", "niger"])),
            ("South Asia",  postureFor(text, keywords: ["pakistan", "india", "afghanistan", "kashmir", "balochistan"])),
            ("Americas",    postureFor(text, keywords: ["haiti", "venezuela", "cartel", "colombia", "narco", "fentanyl"]))
        ]
    }

    var defconLevel: Int {
        let conflictCount = headlines.filter {
            $0.category == .conflict || $0.category == .military
        }.count
        let majorQuakes = filteredEarthquakes.filter {
            $0.severity == .major || $0.severity == .strong
        }.count
        let score = conflictCount * 2 + majorQuakes * 3
        switch score {
        case 0..<5:   return 5
        case 5..<15:  return 4
        case 15..<30: return 3
        case 30..<50: return 2
        default:      return 1
        }
    }

    var defconPercent: Int {
        [5: 95, 4: 72, 3: 48, 2: 24, 1: 10][defconLevel] ?? 72
    }

    enum PostureStatus {
        case stable, elevated, critical

        var label: String {
            switch self {
            case .stable:   return "Stable"
            case .elevated: return "Elevated"
            case .critical: return "Critical"
            }
        }

        var color: Color {
            switch self {
            case .stable:   return .MTSEconomic
            case .elevated: return .MTSMilitary
            case .critical: return .MTSConflict
            }
        }

        var systemImage: String {
            switch self {
            case .stable:   return "checkmark.circle.fill"
            case .elevated: return "exclamationmark.triangle.fill"
            case .critical: return "exclamationmark.octagon.fill"
            }
        }
    }

    private func postureFor(_ text: String, keywords: [String]) -> PostureStatus {
        let count = keywords.filter { text.contains($0) }.count
        switch count {
        case 0..<2: return .stable
        case 2..<4: return .elevated
        default:    return .critical
        }
    }

    private func preferredLocationNames(for item: NewsItem) -> [String] {
        var names: [String] = []
        var seen = Set<String>()

        if let locationName = item.locationName, !locationName.isEmpty {
            let normalized = locationName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !normalized.isEmpty, seen.insert(normalized.lowercased()).inserted {
                names.append(normalized)
            }
        }

        for place in item.entities where place.type == .place {
            let normalized = place.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !normalized.isEmpty, seen.insert(normalized.lowercased()).inserted {
                names.append(normalized)
            }
        }

        return names
    }

    private func matchedHotspot(for candidateNames: [String]) -> MapHotspot? {
        let names = candidateNames
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }

        guard !names.isEmpty else { return nil }

        let hotspotPools = [dynamicHotspots, MapHotspots.all]

        for pool in hotspotPools {
            if let exactMatch = pool.first(where: { hotspot in
                names.contains(hotspot.name.lowercased())
            }) {
                return exactMatch
            }

            if let partialMatch = pool.first(where: { hotspot in
                let hotspotName = hotspot.name.lowercased()
                return names.contains(where: { hotspotName.contains($0) || $0.contains(hotspotName) })
            }) {
                return partialMatch
            }
        }

        return nil
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        async let quakes = earthquakeService.fetch()
        async let news = rssService.fetchAll()
        async let events = eventService.fetchEvents()

        let (q, n, e) = await (quakes, news, events)
        earthquakes = q
        situationEvents = e

        var mergedHeadlines = (n + e.map(\.asNewsItem))
            .sorted { $0.publishedAt > $1.publishedAt }

        for index in mergedHeadlines.indices {
            let text = mergedHeadlines[index].title + " " + mergedHeadlines[index].description
            mergedHeadlines[index].entities = aiService.extractEntities(from: text)
        }

        headlines = mergedHeadlines
        lastUpdated = Date()
        dynamicHotspots = await hotspotService.fetch(from: mergedHeadlines)

        if let selectedID = selectedFeedItem?.id {
            selectedFeedItem = mergedHeadlines.first(where: { $0.id == selectedID })
        } else {
            selectedFeedItem = mergedHeadlines.first
        }
    }
}

#Preview {
    ContentView()
        .environment(AppState())
        .preferredColorScheme(.dark)
}
