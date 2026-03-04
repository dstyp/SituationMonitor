// LiveTVView.swift
// SituationMonitor — live news channel browser + player
//
// Layout: fixed channel sidebar on left, player fills right side.
// HLS channels → AVPlayer (native, full remote control).
// YouTube channels → WKWebView iframe (no YouTube Data API key needed).

import SwiftUI

struct LiveTVView: View {

    @State private var selectedChannel: LiveChannel? = LiveChannels.hlsChannels.first

    var body: some View {
        HStack(spacing: 0) {

            // ── Channel Sidebar ───────────────────────────────────────────
            ChannelSidebar(selectedChannel: $selectedChannel)
                .frame(width: 360)

            // ── Player ────────────────────────────────────────────────────
            ZStack {
                Color.black

                if let channel = selectedChannel {
                    playerView(for: channel)
                        .id(channel.id)      // Forces SwiftUI to recreate on channel change
                } else {
                    noChannelPlaceholder
                }
            }
        }
        .background(Color.black)
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Player Router

    @ViewBuilder
    private func playerView(for channel: LiveChannel) -> some View {
        switch channel.playback {
        case .hls(let url):
            HLSPlayerView(url: url, channelName: channel.name)
        case .youtube(let handle, let fallback):
            YouTubePlayerView(handle: handle, fallbackVideoId: fallback, channelName: channel.name)
        }
    }

    private var noChannelPlaceholder: some View {
        VStack(spacing: 20) {
            Image(systemName: "tv.slash")
                .font(.system(size: 72))
                .foregroundColor(.MTSSecondary)
            Text("Select a channel")
                .font(.title2)
                .foregroundColor(.MTSSecondary)
        }
    }
}

// MARK: - Channel Sidebar

private struct ChannelSidebar: View {

    @Binding var selectedChannel: LiveChannel?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Live News")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.MTSPrimary)
                Text("\(LiveChannels.allChannels.count) channels")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)
            .padding(.bottom, 20)

            Divider().background(Color.MTSBorder)

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {

                    sectionLabel("Live Streams (HLS)")
                    ForEach(LiveChannels.hlsChannels) { channel in
                        ChannelRowView(
                            channel: channel,
                            isSelected: selectedChannel?.id == channel.id
                        )
                        .onTapGesture { selectedChannel = channel }
                    }

                    sectionLabel("YouTube Live")
                    ForEach(LiveChannels.youtubeChannels) { channel in
                        ChannelRowView(
                            channel: channel,
                            isSelected: selectedChannel?.id == channel.id
                        )
                        .onTapGesture { selectedChannel = channel }
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .background(Color.MTSSurface)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundColor(.MTSSecondary)
            .textCase(.uppercase)
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 4)
    }
}
