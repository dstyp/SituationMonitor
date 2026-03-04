// WebcamStreamService.swift
// SituationMonitor — live HLS stream URL extraction for YouTube channels
//
// Resolution chain (stops at first success):
//
//   0. monitor-the-situation.com relay API   — GET /api/youtube/live?channel=@handle
//                                     The Vercel edge proxies to the Railway
//                                     relay server, which uses a residential
//                                     proxy to fetch /@handle/live and extract
//                                     hlsManifestUrl from ytInitialPlayerResponse.
//                                     This is the production path used by the
//                                     web app.  Native URLSession omits the
//                                     Origin header so isDisallowedOrigin()
//                                     returns false and the request is allowed.
//
//   1. InnerTube IOS client         — POST /youtubei/v1/player?key=IOS_KEY
//                                     with X-YouTube-Client-Name/Version headers.
//                                     URL is bound to the Apple TV's IP.
//
//   2. InnerTube TVHTML5 client     — Same endpoint with TV client key.
//
//   3. Channel /live HTML scrape    — Fetch /@handle/live with Chrome UA,
//                                     extract hlsManifestUrl from inline JSON.
//
// No isLive gate: if hlsManifestUrl is present the stream is considered live.

import Foundation

actor WebcamStreamService {

    static let shared = WebcamStreamService()
    private init() {}

    // MARK: - Cache

    private struct CacheEntry { let url: URL; let expiry: Date }
    private var cache: [String: CacheEntry] = [:]
    private let ttl: TimeInterval = 300   // 5 min

    // MARK: - Public API

    func streamURL(forChannel handle: String, fallbackVideoId: String?) async -> URL? {
        let key = "ch:\(handle)"
        if let e = cache[key], e.expiry > Date() { return e.url }

        if let url = await resolve(handle: handle, videoId: fallbackVideoId) {
            cache[key] = CacheEntry(url: url, expiry: Date().addingTimeInterval(ttl))
            return url
        }
        return nil
    }

    func streamURL(for videoId: String) async -> URL? {
        if let e = cache[videoId], e.expiry > Date() { return e.url }

        if let url = await resolve(handle: nil, videoId: videoId) {
            cache[videoId] = CacheEntry(url: url, expiry: Date().addingTimeInterval(ttl))
            return url
        }
        return nil
    }

    func invalidateCache() { cache.removeAll() }

    // MARK: - Resolution chain

    private func resolve(handle: String?, videoId: String?) async -> URL? {

        // 0. monitor-the-situation.com relay — mirrors the JS project's production path.
        //    The relay uses a residential proxy so YouTube serves the real page
        //    with ytInitialPlayerResponse (datacenter IPs get blocked/served
        //    a consent page without stream data).
        if let h = handle, !h.isEmpty {
            if let url = await relayHlsUrl(handle: h) { return url }
        }

        // 1. InnerTube IOS client (direct from Apple TV; URL bound to ATV IP)
        if let vid = videoId, !vid.isEmpty {
            if let url = await innerTube(videoId: vid, client: .ios) { return url }
        }

        // 2. InnerTube TVHTML5 client
        if let vid = videoId, !vid.isEmpty {
            if let url = await innerTube(videoId: vid, client: .tv) { return url }
        }

        // 3. Channel /live page HTML scrape
        if let h = handle, !h.isEmpty {
            if let url = await scrapeChannelLive(handle: h) { return url }
        }

        return nil
    }

    // MARK: - Path 0: monitor-the-situation.com relay

    // Calls the same Vercel edge endpoint the web app uses.
    // Returns response: { videoId?, isLive?, channelName?, hlsUrl? }
    private func relayHlsUrl(handle: String) async -> URL? {
        // Relay expects the channel with @ prefix (e.g. @markets)
        let channelParam = handle.hasPrefix("@") ? handle : "@\(handle)"
        guard let encoded = channelParam.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://monitor-the-situation.com/api/youtube/live?channel=\(encoded)")
        else { return nil }

        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        // No Origin header → isDisallowedOrigin() returns false → allowed
        req.setValue("SituationMonitor/1.0", forHTTPHeaderField: "User-Agent")

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard (resp as? HTTPURLResponse)?.statusCode == 200,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            else { return nil }

            if let hlsString = json["hlsUrl"] as? String,
               !hlsString.isEmpty,
               let hlsURL = URL(string: hlsString) {
                return hlsURL
            }
            return nil
        } catch { return nil }
    }

    // MARK: - Path 1/2: InnerTube

    private enum InnerTubeClient {
        case ios, tv

        var apiKey: String {
            switch self {
            case .ios: return "AIzaSyB-63vPrdThhKuerbB2N_l7Kwwcxj6yUAc"
            case .tv:  return "AIzaSyDCU8hByM-4DrUqREx_tUYJF-5P2wMXzSQ"
            }
        }

        // Numeric ID for X-YouTube-Client-Name header
        var clientId: String {
            switch self {
            case .ios: return "5"
            case .tv:  return "7"
            }
        }

        var clientVersion: String {
            switch self {
            case .ios: return "19.09.3"
            case .tv:  return "7.20230405.08.00"
            }
        }

        var contextPayload: [String: Any] {
            switch self {
            case .ios:
                return [
                    "clientName":    "IOS",
                    "clientVersion": "19.09.3",
                    "deviceModel":   "iPhone16,2",
                    "osName":        "iPhone",
                    "osVersion":     "17.4.0.21E219",
                    "hl": "en", "gl": "US"
                ]
            case .tv:
                return [
                    "clientName":    "TVHTML5",
                    "clientVersion": "7.20230405.08.00",
                    "deviceModel":   "AppleTV",
                    "hl": "en", "gl": "US"
                ]
            }
        }

        var userAgent: String {
            switch self {
            case .ios:
                return "com.google.ios.youtube/19.09.3 (iPhone16,2; U; CPU iOS 17_4 like Mac OS X)"
            case .tv:
                return "Mozilla/5.0 (SMART-TV; Linux; Tizen 5.0) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/2.1 Chrome/56.0.2924.0 TV Safari/537.36"
            }
        }
    }

    private func innerTube(videoId: String, client: InnerTubeClient) async -> URL? {
        guard let url = URL(string:
            "https://www.youtube.com/youtubei/v1/player?prettyPrint=false&key=\(client.apiKey)")
        else { return nil }

        let body: [String: Any] = [
            "videoId": videoId,
            "context": ["client": client.contextPayload] as [String: Any]
        ]

        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("application/json",         forHTTPHeaderField: "Content-Type")
        req.setValue("https://www.youtube.com/", forHTTPHeaderField: "Origin")
        req.setValue("https://www.youtube.com/", forHTTPHeaderField: "Referer")
        req.setValue(client.userAgent,            forHTTPHeaderField: "User-Agent")
        req.setValue(client.clientId,             forHTTPHeaderField: "X-YouTube-Client-Name")
        req.setValue(client.clientVersion,        forHTTPHeaderField: "X-YouTube-Client-Version")

        do {
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard (resp as? HTTPURLResponse)?.statusCode == 200,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let sd  = json["streamingData"] as? [String: Any],
                  let hls = sd["hlsManifestUrl"]  as? String,
                  let out = URL(string: hls)
            else { return nil }
            return out
        } catch { return nil }
    }

    // MARK: - Path 3: HTML scrape

    // Mirrors the relay's own extraction logic (ais-relay.cjs handleYouTubeLiveRequest):
    //   1. Fetch /@handle/live with Chrome UA
    //   2. Find "videoDetails" block, check "isLive":true within the block
    //   3. Extract "hlsManifestUrl" from page HTML, unescape \u0026 → &
    private func scrapeChannelLive(handle: String) async -> URL? {
        let h = handle.hasPrefix("@") ? handle : "@\(handle)"
        guard let pageURL = URL(string: "https://www.youtube.com/\(h)/live") else { return nil }

        var req = URLRequest(url: pageURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        req.setValue(
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
            forHTTPHeaderField: "User-Agent"
        )
        req.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        req.setValue("https://www.youtube.com/", forHTTPHeaderField: "Referer")

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard (resp as? HTTPURLResponse)?.statusCode == 200,
                  let html = String(data: data, encoding: .utf8)
            else { return nil }

            // Require videoDetails + isLive:true block (same as relay logic)
            let detailsIdx = html.range(of: "\"videoDetails\"")
            guard let start = detailsIdx?.upperBound else { return nil }
            let blockEnd = html.index(start, offsetBy: min(5000, html.distance(from: start, to: html.endIndex)))
            let block = String(html[start..<blockEnd])
            guard block.range(of: #""isLive"\s*:\s*true"#, options: .regularExpression) != nil
            else { return nil }

            // Extract hlsManifestUrl anywhere in the page (same as relay)
            guard let raw = capture(#""hlsManifestUrl"\s*:\s*"([^"]+)""#, in: html)
            else { return nil }

            let clean = raw
                .replacingOccurrences(of: "\\u0026", with: "&")
                .replacingOccurrences(of: "\\/",     with: "/")

            return URL(string: clean)
        } catch { return nil }
    }

    // MARK: - Helpers

    private func capture(_ pattern: String, in string: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: string, range: NSRange(string.startIndex..., in: string)),
              let range = Range(match.range(at: 1), in: string)
        else { return nil }
        return String(string[range])
    }
}
