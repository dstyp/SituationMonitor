// YouTubePlayerView.swift
// SituationMonitor — YouTube channel launcher
//
// WebKit / WKWebView is NOT available on tvOS.
// The correct approach is to deep-link into the YouTube app,
// which is available on Apple TV from the App Store.
//
// UIApplication.shared.open() launches the YouTube app directly
// to the channel's live stream URL. If the YouTube app is not
// installed, the user sees the standard "app not found" tvOS prompt.

import SwiftUI

struct YouTubePlayerView: View {

    let handle: String
    let fallbackVideoId: String?
    let channelName: String

    var body: some View {
        ZStack {
            Color.black

            VStack(spacing: 36) {

                // Icon
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 88))
                    .foregroundColor(Color(red: 1, green: 0, blue: 0))

                // Channel name
                Text(channelName)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.MTSPrimary)

                #if os(tvOS)
                Text("Watch live in the YouTube app")
                    .font(.title3)
                    .foregroundColor(.MTSSecondary)
                #else
                Text("Watch live on YouTube")
                    .font(.title3)
                    .foregroundColor(.MTSSecondary)
                #endif

                // Open button
                Button {
                    openInYouTubeApp()
                } label: {
                    Label("Open in YouTube", systemImage: "arrow.up.right.square.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 48)
                        .padding(.vertical, 18)
                        .background(Color(red: 1, green: 0, blue: 0))
                        .cornerRadius(12)
                }

                // Note
                #if os(tvOS)
                Text("The YouTube app must be installed on your Apple TV.")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .padding(.top, 8)
                #endif
            }
            .padding(60)
        }
    }

    // MARK: - Deep Link

    private func openInYouTubeApp() {
        // Prefer the specific video ID if we have one (goes directly to stream)
        // Otherwise open the channel's /live page
        let urlString: String
        if let videoId = fallbackVideoId {
            // youtube:// scheme opens directly in the YouTube app
            urlString = "youtube://www.youtube.com/watch?v=\(videoId)"
        } else {
            let cleanHandle = handle.hasPrefix("@") ? handle : "@\(handle)"
            urlString = "youtube://www.youtube.com/\(cleanHandle)/live"
        }

        // Try YouTube app scheme first
        if let url = URL(string: urlString),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            return
        }

        // Fall back to HTTPS (opens YouTube app via universal link on tvOS)
        let cleanHandle = handle.hasPrefix("@") ? handle : "@\(handle)"
        let fallback = "https://www.youtube.com/\(cleanHandle)/live"
        if let url = URL(string: fallback) {
            UIApplication.shared.open(url)
        }
    }
}
