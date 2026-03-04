// ArticleDetailView.swift
// SituationMonitor — full-screen article detail / reading view
//
// Shown as a modal sheet when a news card is selected.
// Displays: headline, source metadata, AI summary (if key configured),
// full description text, and extracted named entities.

import SwiftUI

struct ArticleDetailView: View {

    let item: NewsItem
    @Environment(\.dismiss) private var dismiss

    @State private var summary: String?
    @State private var isFetchingSummary = false

    var body: some View {
        ZStack(alignment: .topTrailing) {

            // ── Dismiss button ────────────────────────────────────────────
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.MTSSecondary)
                    .padding(40)
            }
            .buttonStyle(.plain)
            .zIndex(1)

            // ── Scrollable content ────────────────────────────────────────
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {

                    // Header metadata
                    headerSection

                    Divider().background(Color.MTSBorder)

                    // AI Summary (async, optional)
                    if isFetchingSummary {
                        summaryLoadingView
                    } else if let summary {
                        summarySection(summary)
                    }

                    // Article body
                    bodySection

                    // Named entities
                    if !item.entities.isEmpty {
                        entitiesSection
                    }

                    // Source link note
                    sourceNote
                }
                .padding(.horizontal, 100)
                .padding(.top, 60)
                .padding(.bottom, 80)
            }
        }
        .background(Color.MTSBackground)
        .task { await fetchSummary() }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Label(item.category.rawValue, systemImage: item.category.systemImage)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(item.category.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(item.category.color.opacity(0.15))
                    .cornerRadius(8)

                if let severity = item.severity {
                    Text(severity.label)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(severity.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(severity.color.opacity(0.14))
                        .cornerRadius(8)
                }
            }

            // Headline
            Text(item.title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.MTSPrimary)
                .lineLimit(nil)

            // Source + time
            HStack(spacing: 12) {
                Text(item.source)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(.MTSAccent)

                Text("·")
                    .foregroundColor(.MTSSecondary)

                Text(item.publishedAt.shortFormatted)
                    .font(.callout)
                    .foregroundColor(.MTSSecondary)
            }
        }
    }

    private var summaryLoadingView: some View {
        HStack(spacing: 12) {
            ProgressView().tint(.MTSAccent)
            Text("Generating AI summary…")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .padding(20)
        .background(Color.MTSSurface)
        .cornerRadius(12)
    }

    private func summarySection(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("AI Summary", systemImage: "sparkles")
                .font(.headline)
                .foregroundColor(.MTSAccent)

            Text(text)
                .font(.body)
                .foregroundColor(.MTSPrimary)
                .lineSpacing(6)
                .padding(20)
                .background(Color.MTSAccent.opacity(0.08))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.MTSAccent.opacity(0.3), lineWidth: 1)
                )
        }
    }

    private var bodySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !item.description.isEmpty {
                Text(item.description)
                    .font(.body)
                    .foregroundColor(.MTSPrimary)
                    .lineSpacing(8)
            } else {
                Text("Full article available at source.")
                    .font(.body)
                    .foregroundColor(.MTSSecondary)
                    .italic()
            }
        }
    }

    private var entitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Key Entities")
                .font(.headline)
                .foregroundColor(.MTSSecondary)

            // Group by type
            ForEach(NewsItem.NamedEntity.EntityType.allCases, id: \.self) { type in
                let group = item.entities.filter { $0.type == type }
                if !group.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(type.rawValue + "s")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.MTSSecondary)
                            .textCase(.uppercase)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(group, id: \.text) { entity in
                                    EntityChip(entity: entity)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var sourceNote: some View {
        HStack {
            Image(systemName: "safari")
                .foregroundColor(.MTSSecondary)
            Text("Full article: \(item.url)")
                .font(.caption)
                .foregroundColor(.MTSSecondary)
                .lineLimit(1)
        }
        .padding(.top, 8)
    }

    // MARK: - AI Summary Fetch

    private func fetchSummary() async {
        // Only fetch if Groq key is set
        guard KeychainService.load(key: .groqAPIKey) != nil else { return }
        isFetchingSummary = true
        summary = await AIService.shared.summarise(article: item)
        isFetchingSummary = false
    }
}

// MARK: - EntityType CaseIterable

extension NewsItem.NamedEntity.EntityType: CaseIterable {
    static var allCases: [Self] = [.person, .place, .organization]
}
