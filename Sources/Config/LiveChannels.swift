// LiveChannels.swift
// SituationMonitor — live news channel configurations
//
// Single ordered list matches the JS project's FULL_LIVE_CHANNELS priority.
// Bloomberg leads (default channel) via bloomberg.com's own manifest service:
//   https://www.bloomberg.com/media-manifest/streams/btv-global.m3u8
//   → Akamai CDN, no ads, no auth, global, up to 1080p
// YouTube channels are played via WebcamStreamService.
// HLS channels play directly via AVPlayer (best quality).

import Foundation

enum LiveChannels {

    // MARK: - All Channels (Bloomberg first, priority order)

    static let allChannels: [LiveChannel] = [

        // ── Default ───────────────────────────────────────────────────────
        // Bloomberg's own manifest service → Akamai CDN (live-prod-global-btv-primary).
        // Extracted from bloomberg.com/live player JS (bb8ddf97 chunk, cdns fallbackStreamUrl).
        // No IMA DAI, no ads, no auth required, Access-Control-Allow-Origin: *.
        // Up to 1080p / 3 Mbps. Global stream.
        LiveChannel(
            id: "bloomberg",
            name: "Bloomberg",
            region: "USA",
            language: "English",
            playback: .hls(url: "https://www.bloomberg.com/media-manifest/streams/btv-global.m3u8")
        ),

        // ── Top English HLS ───────────────────────────────────────────────
        LiveChannel(
            id: "bbcnews",
            name: "BBC News",
            region: "UK",
            language: "English",
            playback: .hls(url: "https://vs-hls-push-uk.live.fastly.md.bbci.co.uk/x=4/i=urn:bbc:pips:service:bbc_news_channel_hd/iptv_hd_abr_v1.m3u8")
        ),
        LiveChannel(
            id: "skynews",
            name: "Sky News",
            region: "UK",
            language: "English",
            playback: .hls(url: "https://linear901-oo-hls0-prd-gtm.delivery.skycdp.com/17501/sde-fast-skynews/master.m3u8")
        ),
        LiveChannel(
            id: "france24",
            name: "France 24",
            region: "France",
            language: "English",
            playback: .hls(url: "https://amg00106-france24-france24-samsunguk-qvpp8.amagi.tv/playlist/amg00106-france24-france24-samsunguk/playlist.m3u8")
        ),
        LiveChannel(
            id: "dw",
            name: "DW News",
            region: "Germany",
            language: "English",
            playback: .hls(url: "https://dwamdstream103.akamaized.net/hls/live/2015526/dwstream103/master.m3u8")
        ),

        // ── YouTube English ───────────────────────────────────────────────
        LiveChannel(
            id: "cnbc",
            name: "CNBC",
            region: "USA",
            language: "English",
            playback: .youtube(handle: "CNBC", fallbackVideoId: "9NyxcX3rhQs")
        ),
        LiveChannel(
            id: "aljazeera",
            name: "Al Jazeera",
            region: "Qatar",
            language: "English",
            playback: .youtube(handle: "AlJazeeraEnglish", fallbackVideoId: "gCNeDWCI0vo")
        ),

        // ── More HLS English ──────────────────────────────────────────────
        LiveChannel(
            id: "trtworld",
            name: "TRT World",
            region: "Turkey",
            language: "English",
            playback: .hls(url: "https://tv-trtworld.medya.trt.com.tr/master.m3u8")
        ),
        LiveChannel(
            id: "cbsnews",
            name: "CBS News",
            region: "USA",
            language: "English",
            playback: .hls(url: "https://cbsn-us.cbsnstream.cbsnews.com/out/v1/55a8648e8f134e82a470f83d562deeca/master.m3u8")
        ),
        LiveChannel(
            id: "nhkworld",
            name: "NHK World",
            region: "Japan",
            language: "English",
            playback: .hls(url: "https://nhkwlive-ojp.akamaized.net/hls/live/2003459/nhkwlive-ojp-en/index_4M.m3u8")
        ),

        // ── More YouTube ──────────────────────────────────────────────────
        LiveChannel(
            id: "euronews",
            name: "Euronews",
            region: "France",
            language: "English",
            playback: .youtube(handle: "euronews", fallbackVideoId: "pykpO5kQJ98")
        ),

        // ── Arabic channels ───────────────────────────────────────────────
        LiveChannel(
            id: "alarabiya",
            name: "Al Arabiya",
            region: "UAE",
            language: "Arabic",
            playback: .hls(url: "https://live.alarabiya.net/alarabiapublish/alarabiya.smil/playlist.m3u8")
        ),
        LiveChannel(
            id: "skynewsarabia",
            name: "Sky News Arabia",
            region: "UAE",
            language: "Arabic",
            playback: .hls(url: "https://live-stream.skynewsarabia.com/c-horizontal-channel/horizontal-stream/index.m3u8")
        ),
        LiveChannel(
            id: "alhadath",
            name: "Al Hadath",
            region: "UAE",
            language: "Arabic",
            playback: .hls(url: "https://av.alarabiya.net/alarabiapublish/alhadath.smil/playlist.m3u8")
        ),
        LiveChannel(
            id: "wion",
            name: "WION",
            region: "India",
            language: "English",
            playback: .youtube(handle: "WIONLive", fallbackVideoId: nil)
        ),
        LiveChannel(
            id: "france24fr",
            name: "France 24 FR",
            region: "France",
            language: "French",
            playback: .youtube(handle: "France24", fallbackVideoId: "l8PMl7tUDIE")
        ),
        LiveChannel(
            id: "dwtv",
            name: "DW عربي",
            region: "Germany",
            language: "Arabic",
            playback: .youtube(handle: "DWArabi", fallbackVideoId: nil)
        ),
    ]

    // MARK: - Compatibility filters

    static var hlsChannels:     [LiveChannel] { allChannels.filter {  $0.isHLS } }
    static var youtubeChannels: [LiveChannel] { allChannels.filter { !$0.isHLS } }
}
