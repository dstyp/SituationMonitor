// LiveChannel.swift
// SituationMonitor — live news channel model

import Foundation

struct LiveChannel: Identifiable, Hashable {
    let id: String
    let name: String
    let region: String
    let language: String
    let playback: PlaybackMethod

    enum PlaybackMethod: Hashable {
        /// Native AVPlayer — best quality, full remote control
        case hls(url: String)
        /// WKWebView YouTube iframe — fallback for channels without public HLS
        case youtube(handle: String, fallbackVideoId: String?)
    }

    var isHLS: Bool {
        if case .hls = playback { return true }
        return false
    }

    var badgeText: String { isHLS ? "HLS" : "YT" }
}
