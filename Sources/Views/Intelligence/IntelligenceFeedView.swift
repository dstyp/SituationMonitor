// IntelligenceFeedView.swift
// Situation Monitor — main intelligence workspace
//
// The main grid now merges the existing direct RSS feed collection with the
// structured Situation Monitor event API. A dedicated event rail sits on the
// trailing edge to mirror the web layout while keeping it easy to reposition.

import SwiftUI
import Observation

struct IntelligenceFeedView: View {

    @State private var vm = IntelligenceViewModel()
    @Environment(AppState.self) private var appState
    @State private var selectedItem: NewsItem?

    var body: some View {
        HStack(spacing: 28) {
            mainPane
            SituationEventRail(events: vm.events) { event in
                selectedItem = event.asNewsItem
            }
            .frame(width: 430)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundGradient)
        .task(id: appState.refreshSequence) {
            await vm.load()
        }
        .sheet(item: $selectedItem) { item in
            ArticleDetailView(item: item)
        }
    }

    private var mainPane: some View {
        VStack(alignment: .leading, spacing: 22) {
            header

            CategoryFilterStrip(
                selectedCategory: Binding(
                    get: { vm.selectedCategory },
                    set: { vm.selectedCategory = $0 }
                ),
                counts: vm.categoryCounts
            )

            if vm.filteredItems.isEmpty && vm.isLoading {
                loadingPlaceholder
            } else if vm.filteredItems.isEmpty {
                emptyState
            } else {
                newsGrid
            }
        }
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Situation Monitor")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.MTSPrimary)

                Text("Direct RSS reporting plus the structured situation events API.")
                    .font(.callout)
                    .foregroundColor(.MTSSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text("\(vm.filteredItems.count) visible")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .monospacedDigit()

                if vm.isLoading {
                    HStack(spacing: 8) {
                        ProgressView().scaleEffect(0.7)
                        Text("Refreshing")
                            .font(.caption)
                            .foregroundColor(.MTSSecondary)
                    }
                } else if let updated = vm.lastUpdated {
                    Text("Updated \(updated.relativeString)")
                        .font(.caption)
                        .foregroundColor(.MTSSecondary)
                }
            }
        }
    }

    private var newsGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 24),
                    GridItem(.flexible(), spacing: 24),
                ],
                spacing: 24
            ) {
                ForEach(vm.filteredItems) { item in
                    NewsCardView(item: item)
                        .onTapGesture { selectedItem = item }
                }
            }
            .padding(.bottom, 8)
        }
    }

    private var loadingPlaceholder: some View {
        VStack(spacing: 24) {
            ProgressView()
                .scaleEffect(2.5)
                .tint(.MTSAccent)
            Text("Loading intelligence feeds…")
                .font(.title3)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 64))
                .foregroundColor(.MTSSecondary)
            Text("No items found")
                .font(.title2)
                .foregroundColor(.MTSPrimary)
            Text("Check your network connection or change the filter.")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.MTSBackground,
                Color(hex: "#0b1020"),
                Color.MTSBackground
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

private struct CategoryFilterStrip: View {
    @Binding var selectedCategory: FeedCategory?
    let counts: [FeedCategory: Int]

    private var availableCategories: [FeedCategory] {
        FeedCategory.allCases.filter { (counts[$0] ?? 0) > 0 }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                filterChip(nil)
                ForEach(availableCategories) { category in
                    filterChip(category)
                }
            }
            .padding(4)
        }
    }

    private func filterChip(_ category: FeedCategory?) -> some View {
        let isSelected = selectedCategory == category
        let count = category.map { counts[$0] ?? 0 } ?? counts.values.reduce(0, +)
        let tint = category?.color ?? .MTSAccent

        return Button {
            selectedCategory = category
        } label: {
            HStack(spacing: 8) {
                Image(systemName: category?.systemImage ?? "line.3.horizontal.decrease.circle")
                    .font(.caption)
                Text(category?.rawValue ?? "All")
                    .font(.callout)
                    .fontWeight(.semibold)
                Text("\(count)")
                    .font(.caption2)
                    .monospacedDigit()
            }
            .foregroundColor(isSelected ? .MTSPrimary : .MTSSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? tint.opacity(0.18) : Color.MTSSurface.opacity(0.88))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? tint : Color.MTSBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct SituationEventRail: View {
    let events: [SituationEvent]
    let onSelect: (SituationEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Live Situation Feed")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.MTSPrimary)
                    Text("Conflict, political, humanitarian, economic, disaster")
                        .font(.caption)
                        .foregroundColor(.MTSSecondary)
                }

                Spacer()

                Text("\(events.count)")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)

            Divider().background(Color.MTSBorder)

            if events.isEmpty {
                VStack(spacing: 14) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.system(size: 32))
                        .foregroundColor(.MTSSecondary)
                    Text("No event data yet")
                        .font(.callout)
                        .foregroundColor(.MTSSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(events) { event in
                            SituationEventRow(event: event) {
                                onSelect(event)
                            }
                        }
                    }
                    .padding(18)
                }
            }
        }
        .background(Color.MTSSurface.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.MTSBorder, lineWidth: 1)
        )
    }
}

private struct SituationEventRow: View {
    let event: SituationEvent
    let action: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text(event.category.rawValue.capitalized)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(event.category.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(event.category.color.opacity(0.16))
                        .cornerRadius(6)

                    Text(event.severity.label)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(event.severity.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(event.severity.color.opacity(0.14))
                        .cornerRadius(6)

                    Spacer()

                    Text(event.createdAt.relativeString)
                        .font(.caption2)
                        .foregroundColor(.MTSSecondary)
                        .monospacedDigit()
                }

                Text(event.title)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(.MTSPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)

                if !event.detail.isEmpty {
                    Text(event.detail)
                        .font(.caption)
                        .foregroundColor(.MTSSecondary)
                        .lineLimit(3)
                }

                HStack(spacing: 8) {
                    Image(systemName: "location")
                        .font(.caption2)
                        .foregroundColor(.MTSSecondary)
                    Text(event.region)
                        .font(.caption)
                        .foregroundColor(.MTSSecondary)
                        .lineLimit(1)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isFocused ? Color.white.opacity(0.08) : Color.black.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isFocused ? event.category.color : Color.MTSBorder, lineWidth: 1.25)
            )
        }
        .buttonStyle(.plain)
        .focused($isFocused)
    }
}

@MainActor
@Observable
final class IntelligenceViewModel {

    var allItems: [NewsItem] = []
    var events: [SituationEvent] = []
    var selectedCategory: FeedCategory? = nil
    var isLoading = false
    var lastUpdated: Date?

    @ObservationIgnored private let rssService = RSSService.shared
    @ObservationIgnored private let eventService = SituationEventService.shared
    @ObservationIgnored private let aiService = AIService.shared

    var filteredItems: [NewsItem] {
        guard let selectedCategory else { return allItems }
        return allItems.filter { $0.category == selectedCategory }
    }

    var categoryCounts: [FeedCategory: Int] {
        Dictionary(grouping: allItems, by: \.category).mapValues(\.count)
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        async let rssItems = rssService.fetchAll()
        async let eventItems = eventService.fetchEvents()

        var mergedItems = await rssItems
        let fetchedEvents = await eventItems
        events = fetchedEvents
        mergedItems.append(contentsOf: fetchedEvents.map(\.asNewsItem))
        mergedItems.sort { $0.publishedAt > $1.publishedAt }

        for index in mergedItems.indices {
            let text = mergedItems[index].title + " " + mergedItems[index].description
            mergedItems[index].entities = aiService.extractEntities(from: text)
        }

        allItems = mergedItems
        lastUpdated = Date()
    }
}
