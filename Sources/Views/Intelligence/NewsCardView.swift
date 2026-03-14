// NewsCardView.swift
// SituationMonitor — individual news article card
//
// Designed for 10-foot viewing: large text, bold category badge,
// prominent source name, clear entity chips.
// Uses MTSCardFocus() modifier for standard focus behaviour.

import SwiftUI

struct NewsCardView: View {

    let item: NewsItem
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // ── Top row: category + timestamp ─────────────────────────────
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    Label(item.category.rawValue, systemImage: item.category.systemImage)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(item.category.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(item.category.color.opacity(0.15))
                        .cornerRadius(8)

                    if let severity = item.severity {
                        Text(severity.label)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(severity.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(severity.color.opacity(0.14))
                            .cornerRadius(8)
                    }
                }

                Spacer()

                Text(item.publishedAt.relativeString)
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .monospacedDigit()
            }

            // ── Headline ──────────────────────────────────────────────────
            Text(item.title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.MTSPrimary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            // ── Description ───────────────────────────────────────────────
            Text(item.description)
                .font(.callout)
                .foregroundColor(.MTSSecondary)
                .lineLimit(2)

            Spacer(minLength: 0)

            Divider().background(Color.MTSBorder)

            // ── Footer: source + entity chips ─────────────────────────────
            HStack(alignment: .center, spacing: 8) {
                Text(item.source)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.MTSAccent)

                Spacer()

                // Show up to 2 entity chips
                ForEach(item.entities.prefix(2), id: \.text) { entity in
                    EntityChip(entity: entity)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 240, alignment: .topLeading)
        .background(Color.MTSSurface)
        .cornerRadius(16)
        .MTSCardFocus(isFocused)
        .focusable()
        .focused($isFocused)
        #if os(tvOS)
        .onPlayPauseCommand {
            // Play/Pause on Siri Remote opens the article detail
            // (Handled by parent via .onTapGesture — this is a tvOS affordance hint)
        }
        #endif
    }
}

// MARK: - Entity Chip

struct EntityChip: View {
    let entity: NewsItem.NamedEntity

    var body: some View {
        Text(entity.text)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(chipColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(chipColor.opacity(0.15))
            .cornerRadius(6)
    }

    private var chipColor: Color {
        switch entity.type {
        case .person:       return .blue
        case .place:        return .green
        case .organization: return .orange
        }
    }
}

// MARK: - Preview

#if DEBUG
#Preview {
    NewsCardView(item: NewsItem(
        id: "preview-1",
        title: "Major Seismic Activity Detected Off Pacific Coast",
        description: "A series of earthquakes measuring up to 6.4 on the Richter scale struck the Pacific coast this morning, triggering tsunami warnings across the region.",
        url: "https://example.com/article",
        source: "Reuters",
        publishedAt: Date().addingTimeInterval(-1800),
        category: .conflict,
        entities: [
            .init(text: "Pacific Coast", type: .place),
            .init(text: "USGS", type: .organization),
        ]
    ))
    .frame(width: 480, height: 260)
    .preferredColorScheme(.dark)
}
#endif
