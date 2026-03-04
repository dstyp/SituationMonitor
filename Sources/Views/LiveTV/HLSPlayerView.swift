// HLSPlayerView.swift
// SituationMonitor — native AVPlayer wrapper for HLS streams
//
// AVPlayer on tvOS gives us full Siri Remote integration, PiP, AirPlay,
// and automatic adaptive bitrate switching — the proper TV experience.
// Much better than WKWebView for streams that have public HLS endpoints.

import SwiftUI
import AVKit

struct HLSPlayerView: View {

    let url: String
    let channelName: String

    var body: some View {
        Group {
            if let streamURL = URL(string: url) {
                _AVPlayerViewController(url: streamURL)
                    .ignoresSafeArea()
                    .overlay(alignment: .topLeading) { liveBadgeOverlay }
            } else {
                errorView(message: "Invalid stream URL")
            }
        }
    }

    private var liveBadgeOverlay: some View {
        HStack(spacing: 8) {
            Circle().fill(Color.red).frame(width: 8, height: 8)
            Text("LIVE  \(channelName)")
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.72))
        .cornerRadius(20)
        .padding(28)
    }

    private func errorView(message: String) -> some View {
        Color.black.overlay(
            VStack(spacing: 16) {
                Image(systemName: "antenna.radiowaves.left.and.right.slash")
                    .font(.system(size: 64))
                    .foregroundColor(.MTSSecondary)
                Text(message)
                    .font(.title3)
                    .foregroundColor(.MTSSecondary)
            }
        )
    }
}

// MARK: - AVPlayerViewController Wrapper

private struct _AVPlayerViewController: UIViewControllerRepresentable {

    let url: URL

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let player     = AVPlayer(url: url)
        let controller = AVPlayerViewController()
        controller.player               = player
        controller.showsPlaybackControls = true
        // Allow background audio when TV enters screensaver
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        try? AVAudioSession.sharedInstance().setActive(true)
        player.play()
        return controller
    }

    func updateUIViewController(_ vc: AVPlayerViewController, context: Context) {
        // SwiftUI uses .id(channel.id) on parent to force recreation on URL change
    }
}
