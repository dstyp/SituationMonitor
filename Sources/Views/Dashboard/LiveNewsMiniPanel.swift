// LiveNewsMiniPanel.swift
// SituationMonitor — compact live news player for the Dashboard tab
//
// HLS channels    → MiniHLSPlayer (AVPlayerViewController, no controls overlay)
// YouTube channels → YouTubeLivePlayer, which uses WebcamStreamService to
//                    extract the live HLS manifest via InnerTube IOS client
//                    (POST /youtubei/v1/player?key=IOS_KEY with proper
//                    X-YouTube-Client-Name/Version headers).  The HLS URL is
//                    generated for the Apple TV's IP so AVPlayer can play it
//                    from the same device.
//
// Channel order matches LiveChannels.allChannels (Bloomberg first).
// YouTube icon indicator shown on YouTube channels; no HLS/YT divider.

import SwiftUI
import AVKit
import Observation

struct LiveNewsMiniPanel: View {

    @Binding var selectedChannel: LiveChannel?

    var body: some View {
        VStack(spacing: 0) {

//            // ── Panel header ──────────────────────────────────────────────
//            panelHeader
//
//            // ── Channel strip ─────────────────────────────────────────────
//            channelStrip
//
//            // ── Player area ───────────────────────────────────────────────
//            playerArea
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        }
        .padding(18)
        .background(.clear)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .glassEffect(.clear, in: .rect(cornerRadius: 40, style: .continuous))
    }

    // MARK: - Header

    private var panelHeader: some View {
        HStack(spacing: 8) {
            Circle().fill(Color.red).frame(width: 7, height: 7)
            Text("LIVE NEWS")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.MTSPrimary)
                .kerning(2)
            Spacer()
            if let ch = selectedChannel {
                Text(ch.region.uppercased())
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.MTSSecondary)
                    .kerning(1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color.black.opacity(0.12))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.MTSBorder).frame(height: 1)
        }
    }

    // MARK: - Channel Strip (single flat list — no HLS/YT divider)

    private var channelStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(LiveChannels.allChannels) { channel in
                    ChannelChip(
                        channel:    channel,
                        isSelected: selectedChannel?.id == channel.id,
                        isYouTube:  !channel.isHLS
                    ) { selectedChannel = channel }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
        }
        .frame(height: 44)
        .background(Color.clear)
    }

    // MARK: - Player

    @ViewBuilder
    private var playerArea: some View {
        if let channel = selectedChannel {
            switch channel.playback {
            case .hls(let urlString):
                if let url = URL(string: urlString) {
                    MiniHLSPlayer(url: url, channelName: channel.name)
                        .id(channel.id)
                } else {
                    streamError("Invalid stream URL")
                }

            case .youtube(let handle, let videoId):
                YouTubeLivePlayer(channel: channel, handle: handle, fallbackVideoId: videoId)
                    .id(channel.id)
            }
        } else {
            noChannelPlaceholder
        }
    }

    private var noChannelPlaceholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "tv.slash")
                .font(.system(size: 36))
                .foregroundColor(.MTSSecondary)
            Text("Select a channel")
                .font(.callout)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }

    private func streamError(_ msg: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "antenna.radiowaves.left.and.right.slash")
                .font(.system(size: 28))
                .foregroundColor(.MTSSecondary)
            Text(msg)
                .font(.caption)
                .foregroundColor(.MTSSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}


// MARK: - Channel Chip

private struct ChannelChip: View {

    let channel:    LiveChannel
    let isSelected: Bool
    var isYouTube:  Bool = false
    let action:     () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if isYouTube {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(Color(red: 1, green: 0.1, blue: 0.1))
                }
                Text(channel.name.truncated(to: 12))
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : .MTSSecondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(isSelected ? Color.MTSAccent : Color.MTSSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isFocused ? Color.MTSAccent : Color.MTSBorder, lineWidth: isFocused ? 2 : 0.5)
            )
            .scaleEffect(isFocused ? 1.07 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
    }
}

// MARK: - Mini HLS Player (native AVPlayer, no controls overlay)

private struct MiniHLSPlayer: UIViewControllerRepresentable {

    let url:         URL
    let channelName: String

    func makeCoordinator() -> Coordinator { Coordinator() }

    /// Holds a strong reference to the player so dismantleUIViewController
    /// can stop it immediately when the channel switches.
    final class Coordinator {
        var player: AVPlayer?
    }

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let player = AVPlayer(url: url)
        context.coordinator.player = player
        let vc = AVPlayerViewController()
        vc.player                = player
        vc.showsPlaybackControls = false
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        try? AVAudioSession.sharedInstance().setActive(true)
        player.play()
        return vc
    }

    func updateUIViewController(_ vc: AVPlayerViewController, context: Context) {}

    /// Called by SwiftUI when this representable leaves the view hierarchy.
    /// Explicitly stops playback so audio doesn't continue after channel switch.
    static func dismantleUIViewController(_ vc: AVPlayerViewController, coordinator: Coordinator) {
        coordinator.player?.pause()
        coordinator.player?.replaceCurrentItem(with: nil)
        coordinator.player = nil
        vc.player = nil
    }
}

// MARK: - YouTube Live Player

/// Uses WebcamStreamService to extract the HLS manifest from YouTube via the
/// InnerTube IOS client (direct from Apple TV — URL is bound to its IP).
/// Falls back to an "Open YouTube" deep-link button when the stream is offline.

@MainActor
@Observable
private final class YTLivePlayerVM {

    enum Status { case loading, playing, offline }

    var player: AVPlayer?
    var status: Status = .loading

    @ObservationIgnored private let service  = WebcamStreamService.shared
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    func load(handle: String, fallbackVideoId: String?) {
        guard !handle.isEmpty else { status = .offline; return }

        loadTask?.cancel()
        loadTask = nil
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        status = .loading

        loadTask = Task {
            let url = await service.streamURL(forChannel: handle, fallbackVideoId: fallbackVideoId)
            guard !Task.isCancelled else { return }

            if let url {
                let p = AVPlayer(url: url)
                try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
                try? AVAudioSession.sharedInstance().setActive(true)
                p.play()
                self.player = p
                self.status = .playing
            } else {
                self.status = .offline
            }
        }
    }

    func stop() {
        loadTask?.cancel()
        loadTask = nil
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        status = .loading
    }
}

private struct YouTubeLivePlayer: View {

    let channel:         LiveChannel
    let handle:          String
    let fallbackVideoId: String?

    @State private var vm = YTLivePlayerVM()

    var body: some View {
        ZStack {
            Color.black

            switch vm.status {
            case .loading:
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text(channel.name)
                        .font(.system(size: 13))
                        .foregroundColor(.MTSSecondary)
                }

            case .playing:
                if let player = vm.player {
                    PlayerLayerView(player: player)
                }

            case .offline:
                offlineFallback
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear   { vm.load(handle: handle, fallbackVideoId: fallbackVideoId) }
        .onDisappear { vm.stop() }
    }

    private var offlineFallback: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 44))
                .foregroundColor(Color(red: 1, green: 0, blue: 0))

            Text(channel.name)
                .font(.headline.bold())
                .foregroundColor(.MTSPrimary)

            Text("Stream offline or unavailable")
                .font(.system(size: 11))
                .foregroundColor(.MTSSecondary)

            Button(action: openInYouTube) {
                Label("Open YouTube", systemImage: "arrow.up.right.square.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.red)
                    .cornerRadius(8)
            }
            .buttonStyle(.plain)
        }
    }

    private func openInYouTube() {
        let candidates: [String] = [
            fallbackVideoId.map { "youtube://www.youtube.com/watch?v=\($0)" } ?? "",
            "https://www.youtube.com/@\(handle)/live",
        ].filter { !$0.isEmpty }

        for urlString in candidates {
            guard let url = URL(string: urlString) else { continue }
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return
            }
        }

        if let url = URL(string: "https://www.youtube.com/@\(handle)/live") {
            UIApplication.shared.open(url)
        }
    }
}
