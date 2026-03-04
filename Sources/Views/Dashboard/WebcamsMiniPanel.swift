// WebcamsMiniPanel.swift
// SituationMonitor — repurposable panel (centre column of Dashboard bottom strip)
//
// Webcams removed. PlayerLayerView is kept here as it is shared with
// LiveNewsMiniPanel (YouTubeLivePlayer uses it to render AVPlayer output).

import SwiftUI
import AVFoundation

// MARK: - AVPlayerLayer view (shared with LiveNewsMiniPanel)

struct PlayerLayerView: UIViewRepresentable {

    let player: AVPlayer

    func makeUIView(context: Context) -> _PlayerLayerView {
        let v = _PlayerLayerView()
        v.setPlayer(player)
        return v
    }

    func updateUIView(_ uiView: _PlayerLayerView, context: Context) {
        uiView.setPlayer(player)
    }

    final class _PlayerLayerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }

        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

        override init(frame: CGRect) {
            super.init(frame: frame)
            playerLayer.videoGravity = .resizeAspectFill
            backgroundColor = .black
        }

        required init?(coder: NSCoder) { fatalError() }

        func setPlayer(_ player: AVPlayer) {
            playerLayer.player = player
        }
    }
}

// MARK: - Panel (empty — ready to repurpose)

struct WebcamsMiniPanel: View {
    let headlines: [NewsItem]

    @State private var selectedItem: NewsItem?

    var body: some View {
        VStack(spacing: 0) {
            panelHeader

            if headlines.isEmpty {
                emptyState
            } else {
                headlineList
            }
        }
        .padding(18)
        .background(.clear)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 40, style: .continuous))
        .sheet(item: $selectedItem) { item in
            ArticleDetailView(item: item)
        }
    }

    private var panelHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "newspaper.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.MTSAccent)
            Text("INTELLIGENCE FEED")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.MTSPrimary)
                .kerning(2)
            Spacer()
            Text("\(headlines.count)")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.MTSSecondary)
                .monospacedDigit()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color.black.opacity(0.12))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.MTSBorder).frame(height: 1)
        }
    }

    private var headlineList: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 10) {
                ForEach(Array(headlines.prefix(8).enumerated()), id: \.element.id) { index, item in
                    HeadlineRow(
                        item: item,
                        rank: index + 1
                    ) {
                        selectedItem = item
                    }
                }
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "newspaper")
                .font(.system(size: 34))
                .foregroundColor(.MTSSecondary)
            Text("Waiting for intelligence feeds")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct HeadlineRow: View {
    let item: NewsItem
    let rank: Int
    let action: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Text(String(format: "%02d", rank))
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.MTSSecondary)
                    .frame(width: 24, alignment: .leading)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .center, spacing: 8) {
                        Label(item.category.rawValue, systemImage: item.category.systemImage)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(item.category.color)
                            .lineLimit(1)

                        Spacer(minLength: 8)

                        Text(item.publishedAt.relativeString)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.MTSSecondary)
                            .monospacedDigit()
                    }

                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.MTSPrimary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)

                    Text(item.source.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.MTSAccent)
                        .kerning(1)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isFocused ? Color.white.opacity(0.10) : Color.black.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isFocused ? Color.MTSAccent : Color.MTSBorder, lineWidth: isFocused ? 2 : 1)
            )
            .scaleEffect(isFocused ? 1.02 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
    }
}
