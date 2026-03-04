# SituationMonitor — Architecture Reference

Technical deep-dive. Covers data flow, concurrency model, service design, UI patterns, and how each component connects.

---

## Overview

The app is a standard SwiftUI MVVM architecture with Swift actors for all service/data layers. There are no third-party dependencies — everything is built on Apple frameworks.

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                        │
│   IntelligenceFeedView · LiveTVView · IntelMapView          │
│   MarketsView · SettingsView                                │
└────────────────────┬────────────────────────────────────────┘
                     │  @StateObject ViewModels (ObservableObject)
┌────────────────────▼────────────────────────────────────────┐
│                      View Models                            │
│   IntelligenceViewModel · MapViewModel · MarketsViewModel   │
└────────────────────┬────────────────────────────────────────┘
                     │  async/await calls
┌────────────────────▼────────────────────────────────────────┐
│                   Service Actors                            │
│   RSSService · EarthquakeService · MarketService            │
│   ChannelService · AIService                                │
└────────────────────┬────────────────────────────────────────┘
                     │  URLSession / NLTagger / Keychain
┌────────────────────▼────────────────────────────────────────┐
│              External Data Sources                          │
│   RSS feeds · USGS · CoinGecko · Groq · HLS streams        │
└─────────────────────────────────────────────────────────────┘
```

---

## Concurrency Model

Every service is a Swift `actor`. This means:

- All internal state (caches, buffers) is automatically thread-safe
- No `DispatchQueue`, no `@synchronized`, no manual locks anywhere
- Callers `await` results on whatever actor/thread they are on
- `@MainActor` is used on all `ObservableObject` view models to ensure `@Published` property updates always happen on the main thread

```swift
// Services are actors — isolated state, awaitable interface
actor RSSService {
    private var cache: [String: CacheEntry] = [:]   // actor-isolated, safe

    func fetchAll() async -> [NewsItem] {
        // Called with: await RSSService.shared.fetchAll()
    }
}

// View models are @MainActor ObservableObjects
@MainActor
final class IntelligenceViewModel: ObservableObject {
    @Published var allItems: [NewsItem] = []

    func load() async {
        // Calls actor services — suspends while waiting, never blocks
        let items = await RSSService.shared.fetchAll()
        allItems = items   // back on main actor, safe to publish
    }
}
```

---

## Data Flow — Intelligence Feed

Step by step from app launch to articles on screen:

```
1. App launches
   └── AppState.init() → starts 5-minute refresh Timer

2. IntelligenceFeedView appears
   └── .task { await vm.load() }

3. IntelligenceViewModel.load()
   └── RSSService.shared.fetchAll()
       └── TaskGroup: fires one task per feed (30+ concurrent)
           Each task:
           ├── Check cache (TTL: 5 min) → return if fresh
           ├── URLSession.data(for: request) — 15s timeout
           ├── RSSParser.parse(data:feed:)
           │   └── XMLParser (Foundation) — handles RSS 2.0 + Atom
           │       strips HTML tags, decodes entities, parses dates
           └── Store in cache, return [NewsItem]
       Merge all results → deduplicate by URL → sort newest first

4. Entity extraction (concurrent across all items)
   └── TaskGroup over fetched articles
       Each article: AIService.extractEntities(from: title + description)
       └── NLTagger(.nameType) — extracts Person, Place, Organisation
           Runs synchronously on calling thread (no network)

5. @Published allItems = fetched → SwiftUI re-renders grid
```

---

## Data Flow — Live TV

```
User selects a channel from sidebar
└── selectedChannel state updates → SwiftUI destroys old player, creates new

HLS channel:
└── HLSPlayerView(url:) → _AVPlayerViewController
    ├── AVPlayer(url: m3u8URL)
    ├── player.play()
    ├── AVAudioSession category = .playback (background audio)
    └── AVPlayerViewController handles: bitrate adaptation, Siri Remote,
        AirPlay, PiP, on-screen controls — all automatic

YouTube channel:
└── YouTubePlayerView(handle:fallbackVideoId:)
    ├── ChannelService.shared.resolveYouTubeLiveId(handle:)
    │   ├── Fetch https://youtube.com/@handle/live
    │   ├── Regex extract videoId from page JSON
    │   └── Cache result 5 min
    └── Show "Open in YouTube" button
        └── UIApplication.shared.open(youtube://...URL)
            Launches YouTube app → direct to live stream
```

---

## Data Flow — Map

```
IntelMapView appears
└── .task { await vm.load() }
    └── EarthquakeService.shared.fetch()
        ├── Try USGS significant_week GeoJSON
        │   endpoint: earthquake.usgs.gov/earthquakes/feed/v1.0/summary/significant_week.geojson
        ├── If empty → try USGS 2.5_day GeoJSON
        └── parseGeoJSON: feature array → [EarthquakeEvent]
            Each event: CLLocationCoordinate2D(lat, lon), magnitude, depth, time

Map renders:
└── SwiftUI Map { ForEach(earthquakes) { Annotation } }
    Each annotation:
    └── EarthquakePin view — Circle scaled by magnitude, coloured by severity
        Minor: yellow  Moderate: orange  Strong: red  Major: purple
        Outer ring: 1.8× size, 25% opacity (glow effect)

User selects pin:
└── selectedEvent state updates
    └── EventDetailBanner slides up from bottom (transition: .move + .opacity)
        Shows: magnitude, severity label, place name, depth, relative time
```

---

## Data Flow — Markets

```
MarketsView appears
└── .task { await vm.load() }
    └── MarketService.shared.fetchCrypto()
        URL: api.coingecko.com/api/v3/coins/markets
             ?vs_currency=usd&ids=bitcoin,ethereum,...
             &order=market_cap_desc&price_change_percentage=24h
        ├── URLSession.data(for: request)
        ├── JSONDecoder().decode([MarketItem].self, from: data)
        │   MarketItem is Codable — CodingKeys map snake_case JSON
        └── Cache 5 min, return [MarketItem]

Grid renders 10 MarketCardViews
Each card: symbol, name, price, 24h %, market cap
```

---

## RSS Parser Design

The `RSSParser` enum exposes one static function: `parse(data:feed:) -> [NewsItem]`. Internally it uses a class `_XMLFeedParser` that implements `XMLParserDelegate`.

It handles both feed formats:

```
RSS 2.0:               Atom:
<rss>                  <feed>
  <channel>              <entry>
    <item>                 <title>
      <title>              <link href="...">
      <link>               <summary>
      <description>        <updated>
      <pubDate>            <id>
      <guid>             </entry>
    </item>            </feed>
  </channel>
</rss>
```

Key details:
- CDATA blocks are handled via `foundCDATA` delegate method (many feeds wrap descriptions in CDATA)
- HTML is stripped with a regex (`<[^>]+>` → space) then common entities are decoded
- Dates are parsed through ISO 8601 first (Atom), then RFC 822 variants (RSS)
- Deduplication by URL happens in `RSSService` after all feeds are merged, not in the parser
- The parser is stateful but created fresh per feed — no shared state between concurrent parses

---

## Keychain Design

`KeychainService` is a pure enum (no instances) with three static functions: `save`, `load`, `delete`, plus a convenience `saveOrDelete` used from Settings.

```
Keychain item structure:
  kSecClass:       kSecClassGenericPassword
  kSecAttrAccount: "com.situationmonitor.<keyname>"   ← unique per key
  kSecValueData:   UTF-8 encoded string value

Save: SecItemDelete (remove existing) then SecItemAdd (write new)
Load: SecItemCopyMatching with kSecReturnData + kSecMatchLimitOne
Delete: SecItemDelete
```

Keys never go to `UserDefaults`. The Settings view loads all keys on `onAppear`, edits them in local `@State`, and writes them all to Keychain only when the user presses Save. Clearing a field and saving deletes the key from Keychain.

---

## AppState + Refresh Cycle

`AppState` is an `ObservableObject` held at the root `App` struct as `@StateObject` and injected everywhere via `.environmentObject`. It owns:

1. **`selectedTab`** — drives TabView selection (set from anywhere via environment)
2. **`refreshTrigger`** — a `PassthroughSubject<Void, Never>` that fires on the timer
3. **The refresh Timer** — fires every 5 minutes, sends on `refreshTrigger`

Each tab subscribes:
```swift
.onReceive(appState.refreshTrigger) {
    Task { await vm.load() }
}
```

This means all tabs refresh in the background on the same 5-minute cycle regardless of which tab is visible. The user always sees fresh data when they switch tabs.

---

## Colour Theme

All colours are defined in `Color+Theme.swift` as `static let` extensions on `SwiftUI.Color`. The palette is designed for dark rooms and 10-foot viewing distances:

```
wmBackground  #080810   True near-black — absorbs ambient light
wmSurface     #111120   Cards, sidebars — slightly elevated
wmBorder      #252538   Subtle separators
wmPrimary     #eeeef5   Main text — near-white, high contrast
wmSecondary   #8888aa   Secondary text — muted blue-grey
wmAccent      #3d8bfe   Focus rings, links, active badges
```

Category colours are mapped via `FeedCategory.color` computed property. Earthquake severity colours are mapped via `EarthquakeEvent.Severity.color`. This keeps all colour decisions out of individual view files.

---

## Focus Model (tvOS)

tvOS uses a focus engine — the Siri Remote D-pad moves focus between focusable elements. SwiftUI handles this automatically for `Button`, `TextField`, and `List` rows. For custom cards, two things are needed:

```swift
@FocusState private var isFocused: Bool

SomeView()
    .focusable()          // marks this view as a focus candidate
    .focused($isFocused)  // binds focus state to local var
    .wmCardFocus(isFocused)  // applies blue border + scale effect
```

The `.wmCardFocus(_:)` modifier (defined in `Extensions.swift`) applies:
- 3pt blue border when focused, 1pt grey border when not
- `scaleEffect(1.04)` when focused — subtle zoom that indicates selection
- Blue glow shadow when focused
- Spring animation on all transitions

---

## Why No Third-Party Dependencies

The situationmonitor web app uses ~40 npm packages. This app uses zero Swift packages beyond Apple's frameworks. Reasons:

1. **tvOS framework availability** — many popular Swift packages don't support tvOS
2. **Stability** — no upstream breakage, no Package.resolved conflicts
3. **App size** — smaller binary, faster download to Apple TV
4. **Everything needed is in the SDK** — URLSession, XMLParser, JSONDecoder, NLTagger, MapKit, AVPlayer cover all requirements

The tradeoff is more hand-written code (the RSS parser, the Keychain wrapper) — but these are small, fully understood, and easy to debug.

---

## What Is Not In This App (Yet)

Features present in monitor-the-situation.com that are not yet in this tvOS app:

| Feature | Reason deferred | Phase |
|---------|----------------|-------|
| AIS vessel tracking | Requires AISStream API key + map overlay work | 2 |
| OpenSky aircraft | Map overlay + filtering logic | 2 |
| ACLED conflict events | Data model + map overlay | 2 |
| Military bases | Config data + map layer | 2 |
| Country Instability Index | Complex multi-signal algorithm | 3 |
| Focal point detection | Cross-signal correlation engine | 3 |
| Stock indices (Finnhub) | UI work for non-crypto markets | 2 |
| FRED economic data | Charts + data model | 2 |
| NASA FIRMS fires | Map layer | 2 |
| Prediction markets | Polymarket integration | 3 |
| Breaking news alerts | Top ticker UI | 2 |
| TopShelf extension | Separate Xcode target | 3 |
| Siri integration | Intent/extension work | 3 |
| Foundation Models | Waiting for tvOS support | 3 |
