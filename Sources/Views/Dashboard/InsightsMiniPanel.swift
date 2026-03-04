// InsightsMiniPanel.swift
// SituationMonitor — AI insights + regional strategic posture panel
//
// Rightmost 20% column of the Dashboard bottom strip.
// Divided into two sections:
//
//   World Brief  — top 6 latest headlines, scrollable
//   Strategic Posture — per-region threat assessment derived from live news
//
// The posture assessment is computed by DashboardViewModel by scanning
// article text for region-specific keywords. It is not AI — it's a
// heuristic that updates whenever the news feed refreshes.

import SwiftUI

struct InsightsMiniPanel: View {

    let headlines: [NewsItem]
    let posture:   [(region: String, status: DashboardViewModel.PostureStatus)]

    var body: some View {
        VStack(spacing: 0) {

            // ── World Brief ───────────────────────────────────────────────
            worldBriefSection
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider().background(Color.MTSBorder)

            // ── Strategic Posture ─────────────────────────────────────────
            strategicPostureSection
        }
        .padding(18)
        .background(.clear)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 40, style: .continuous))
    }

    // MARK: - World Brief

    private var worldBriefSection: some View {
        VStack(spacing: 0) {

            // Header
            HStack(spacing: 8) {
                Image(systemName: "text.bubble.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.MTSAccent)
                Text("WORLD BRIEF")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.MTSPrimary)
                    .kerning(2)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color.black.opacity(0.12))
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.MTSBorder).frame(height: 1)
            }

            // Headlines list
            if headlines.isEmpty {
                Spacer()
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 24))
                    .foregroundColor(.MTSSecondary)
                Text("Loading…")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .padding(.top, 8)
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(headlines.enumerated()), id: \.element.id) { index, item in
                            BriefRow(item: item, index: index + 1)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    // MARK: - Strategic Posture

    private var strategicPostureSection: some View {
        VStack(spacing: 0) {

            // Header
            HStack(spacing: 8) {
                Image(systemName: "globe.americas.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.MTSMilitary)
                Text("STRATEGIC POSTURE")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.MTSPrimary)
                    .kerning(1.5)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.12))
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.MTSBorder).frame(height: 1)
            }

            // Region rows
            VStack(spacing: 0) {
                ForEach(posture, id: \.region) { entry in
                    PostureRow(region: entry.region, status: entry.status)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

// MARK: - Brief Row

private struct BriefRow: View {

    let item:  NewsItem
    let index: Int

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 8) {

            // Index number
            Text("\(index)")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.MTSSecondary)
                .frame(width: 14, alignment: .trailing)
                .padding(.top, 2)

            // Category dot
            Circle()
                .fill(item.category.color)
                .frame(width: 5, height: 5)
                .padding(.top, 5)

            // Headline
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isFocused ? .MTSPrimary : .MTSPrimary.opacity(0.9))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.publishedAt.relativeString)
                    .font(.system(size: 9))
                    .foregroundColor(.MTSSecondary)
            }

            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(isFocused ? Color.white.opacity(0.08) : Color.clear)
        .cornerRadius(6)
        .padding(.horizontal, 4)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(isFocused ? Color.MTSAccent.opacity(0.5) : Color.clear, lineWidth: 1)
                .padding(.horizontal, 4)
        )
        .scaleEffect(isFocused ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.12), value: isFocused)
        .focusable()
        .focused($isFocused)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.MTSBorder.opacity(0.4))
                .frame(height: 0.5)
                .padding(.horizontal, 10)
        }
    }
}

// MARK: - Posture Row

private struct PostureRow: View {

    let region: String
    let status: DashboardViewModel.PostureStatus

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: status.systemImage)
                .font(.system(size: 10))
                .foregroundColor(status.color)
                .frame(width: 14)

            Text(region)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.MTSPrimary)

            Spacer()

            Text(status.label.uppercased())
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(status.color)
                .kerning(0.5)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.MTSBorder.opacity(0.3))
                .frame(height: 0.5)
                .padding(.horizontal, 8)
        }
    }
}
