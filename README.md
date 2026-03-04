# SituationMonitor

Real-time global intelligence dashboard for Apple TV (tvOS 26+).

A native Swift/SwiftUI port of [monitor-the-situation.com](https://monitor-the-situation.com), built for the 10-foot TV experience. Fetches all data directly from source APIs — no proxy server, no middleman.

---

## Quick Start

Open the project file. Build. Run.

In Xcode: select an **Apple TV simulator** as the destination → **⌘R**.

> **Signing:** For the simulator you need no Team ID and no provisioning profile.
> Go to the target → Signing & Capabilities → uncheck "Automatically manage signing" → set Team to None → set Certificate to "Sign to Run Locally".
> A Team ID is only required when deploying to a physical Apple TV.

---

## What This App Is

SituationMonitor is a passive, always-on intelligence dashboard designed to sit on a TV and give a continuous picture of what is happening in the world. It combines:

- **Live international news** from 30+ direct RSS sources
- **Live TV streams** from 15 news channels
- **Seismic activity** plotted on a world map in real time
- **Cryptocurrency market data**
- **On-device AI** for entity extraction and optional cloud summarisation

Everything is designed for the 10-foot viewing experience: large cards, high contrast, D-pad navigation, no touch or mouse required.

---

## Tabs

### 1. Intelligence

The main news feed. Fetches RSS directly from 30+ international sources concurrently and displays articles as a 3-column card grid.

**Left sidebar** — filter by category:
- All News, Conflict, Military, Economic, Climate, Cyber, Science

**Each card shows:**
- Category badge with colour coding
- Headline (3 lines max)
- Description excerpt
- Source name
- Time since published
- Up to 2 named entity chips (people, places, organisations) extracted on-device

**Selecting a card** opens a full-screen article detail view showing:
- Full headline and metadata
- AI-generated 2-sentence summary (if Groq key is configured)
- Full description text
- All extracted entities grouped by type (Persons, Places, Organisations)
- Source URL

Data refreshes every 5 minutes automatically, or whenever the app-level refresh timer fires. All 30+ feeds are fetched concurrently using Swift `TaskGroup` — the whole refresh completes in the time it takes the slowest single feed to respond.

**Sources include:** Reuters, BBC World, Al Jazeera, DW News, France 24, Sky News, The Guardian, AP News, NY Times World, Japan Times, Times of India, SCMP, Bellingcat, RFE/RL, Kyiv Independent, Defense News, Bloomberg Markets, WSJ, Financial Times, Science Magazine, Nature, NASA, Inside Climate News, The Hacker News, Krebs on Security, and more.

---

### 2. Live TV

A channel browser with a live player. The sidebar lists all 15 channels split into two groups.

**HLS Streams — played via AVPlayer (native)**

These broadcasters expose public `.m3u8` HLS manifest URLs for OTT/smart TV distribution. AVPlayer handles them natively with full Siri Remote integration, automatic adaptive bitrate, AirPlay support, and PiP.

| Channel | Region | Language |
|---------|--------|----------|
| DW News | Germany | English |
| France 24 | France | English |
| TRT World | Turkey | English |
| CBS News | USA | English |
| Sky News | UK | English |
| Al Arabiya | UAE | Arabic |
| Sky News Arabia | UAE | Arabic |
| Al Hadath | UAE | Arabic |

**YouTube Live — deep-linked to YouTube app**

WebKit/WKWebView is not available on tvOS. For YouTube channels, the app shows a channel card with an "Open in YouTube" button. Pressing it launches the YouTube app (which must be installed on the Apple TV) directly to the channel's live stream using the `youtube://` URL scheme, with a universal HTTPS link as fallback.

| Channel | Region |
|---------|--------|
| Bloomberg | USA |
| Al Jazeera English | Qatar |
| Euronews | France |
| CNBC | USA |
| WION | India |
| NHK World | Japan |
| France 24 (Français) | France |
| DW Arabic | Germany |

**HLS stream URLs** are CDN endpoints that broadcasters rotate periodically. If a stream fails, update the URL in `Sources/Config/LiveChannels.swift` and regenerate with `xcodegen generate`.

---

### 3. Map

A MapKit world map showing seismic events from the USGS earthquake feed. No WebGL, no deck.gl — full native MapKit.

**What is shown:**
- Every significant earthquake from the past 7 days (USGS `significant_week` feed)
- Falls back to all M2.5+ events from the past 24 hours if no significant events are found
- Each pin is scaled and colour-coded by magnitude

**Pin colours:**
- Yellow — Minor (M2.5–4)
- Orange — Moderate (M4–6)
- Red — Strong (M6–7)
- Purple — Major (M7+)

**Selecting a pin** opens a detail banner at the bottom showing magnitude, location, depth in km, and time since event.

A legend is always visible in the top-right corner. The map uses satellite imagery style for maximum geographic clarity.

**Phase 2** will add: conflict events (ACLED), military base markers, AIS vessel positions, aircraft positions from OpenSky, and NASA FIRMS fire detections — all as additional toggleable layers.

---

### 4. Markets

Cryptocurrency price data from the CoinGecko public API. No API key required.

**What is shown:**
- 10 coins: Bitcoin, Ethereum, Solana, XRP, Cardano, Avalanche, Polkadot, Chainlink, Dogecoin, Litecoin
- Current USD price
- 24-hour price change (green / red with direction arrow)
- Market capitalisation (compact — e.g. $1.2T)
- Total 24h trading volume

Cards are arranged in a 4-column grid, each focusable with the D-pad. Data is cached for 5 minutes. CoinGecko's public tier allows approximately 30 requests per minute — well within what the app needs.

A prompt at the bottom of the Markets tab notes that adding a Finnhub API key in Settings will unlock global stock indices, forex rates, and additional market data in Phase 2.

---

### 5. Settings

API key management and app information.

**API Keys section**

All keys are stored in the iOS/tvOS **Keychain** — never in UserDefaults, never in source code. The text fields use the tvOS on-screen keyboard (or Siri dictation). Pressing "Save API Keys" writes all non-empty values to the Keychain and deletes any that were cleared.

Keys are entirely optional. The app shows what each key unlocks and where to get it (all have free tiers):

| Key | Unlocks | Get it free at |
|-----|---------|----------------|
| Groq API | AI 2-sentence summaries on every article | console.groq.com |
| Finnhub | Stock indices, forex (Phase 2) | finnhub.io |
| FRED | US/global economic indicators (Phase 2) | fred.stlouisfed.org |
| AISStream | Live vessel tracking on map (Phase 2) | aisstream.io |
| NASA FIRMS | Satellite fire detection on map (Phase 2) | firms.modaps.eosdis.nasa.gov |

**Always Free section**

Shows the data sources that work with no configuration at all: USGS, NASA EONET, Open-Meteo, CoinGecko, OpenSky Network, and the RSS feed collection.

**About section**

Summarises the data strategy, AI tiers, live TV approach, map tech, and privacy stance (no analytics, no telemetry, all keys stay on device).

---

## How Data Works

### Direct Source Fetching

The web version of monitor-the-situation.com routes all API calls through a Vercel proxy because web browsers enforce CORS — they block cross-origin requests from JavaScript unless the remote server explicitly permits them. A native Swift app using `URLSession` has no such restriction. Every network call in this app goes directly to the source:

```
tvOS App (URLSession)
  ├── earthquake.usgs.gov          — GeoJSON, no key
  ├── api.coingecko.com            — JSON, no key
  ├── feeds.reuters.com            — RSS/XML, no key
  ├── feeds.bbci.co.uk             — RSS/XML, no key
  ├── ... (28 more RSS feeds)
  ├── api.groq.com                 — JSON, user key (optional)
  └── dwamdstream103.akamaized.net — HLS stream, no key
```

No relay server. No Vercel functions. No Railway. No API costs to run.

### Caching

Every service caches its last successful response in memory:

| Data | Cache TTL | Reason |
|------|-----------|--------|
| RSS feeds | 5 min | TV is passive; 5 min is responsive without hammering sources |
| Earthquakes | 10 min | USGS updates infrequently |
| Crypto prices | 5 min | CoinGecko rate limit: ~30 req/min |
| YouTube live ID | 5 min | Avoid repeated HTML scraping |

On any network error, the service returns the last cached result rather than an empty state. The app always shows something.

### Refresh Cycle

`AppState` holds a `Timer` that fires every 5 minutes and publishes a `refreshTrigger` event via `PassthroughSubject`. Each tab's view model subscribes with `.onReceive(appState.refreshTrigger)` and re-fetches its data. This means all tabs stay current without any tab needing to be visible.

---

## How AI Works

### Always Available (no key, on-device)

**NLTagger** — Apple's Natural Language framework, built into tvOS. Used on every article as it loads:
- Extracts named entities: people, places, organisations
- Runs synchronously in a `TaskGroup` across all fetched articles
- Zero network calls, works offline, no model download

**NLLanguageRecognizer** — detects the language of any text. Used to correctly handle articles from non-English feeds.

### Optional Cloud AI (Groq key)

When a Groq API key is present in the Keychain, opening any article detail view triggers a background call to Groq's API using `llama-3.1-8b-instant`. The prompt instructs the model to produce exactly 2 factual sentences focused on who, what, where, and why it matters. The summary appears in a highlighted box above the article body.

Groq's free tier provides 14,000 requests per day — more than enough for a personal dashboard.

### Future: Apple Foundation Models

The `AIService` actor is designed so that a Foundation Models tier can be inserted above Groq once Apple adds tvOS support (expected with a future Apple TV hardware refresh). The abstraction is already there — it will be a single new function in `AIService.swift`.

---

## File Structure

```
SituationMonitor/
├── project.yml                          XcodeGen build config
├── README.md                            This file
├── docs/
│   └── ARCHITECTURE.md                  Deep-dive technical reference
└── Sources/
    ├── App/
    │   ├── SituationMonitorApp.swift       @main entry point
    │   ├── ContentView.swift             Root TabView (5 tabs)
    │   └── AppState.swift               Shared state + refresh timer
    ├── Models/
    │   ├── NewsItem.swift               Article model + FeedCategory enum
    │   ├── LiveChannel.swift            Channel model (HLS vs YouTube)
    │   ├── EarthquakeEvent.swift        USGS event model + severity
    │   └── MarketItem.swift             CoinGecko coin model (Codable)
    ├── Services/
    │   ├── RSSService.swift             Concurrent RSS fetcher + cache (actor)
    │   ├── EarthquakeService.swift      USGS GeoJSON fetcher (actor)
    │   ├── MarketService.swift          CoinGecko fetcher (actor)
    │   ├── ChannelService.swift         YouTube live ID resolver (actor)
    │   ├── AIService.swift              NLTagger + Groq summarisation (actor)
    │   └── KeychainService.swift        Keychain read/write/delete
    ├── Config/
    │   ├── NewsFeeds.swift              All RSS feed URLs + categories
    │   ├── LiveChannels.swift           HLS URLs + YouTube handles
    │   └── AppConstants.swift           API endpoints, cache TTLs, keys
    ├── Utils/
    │   ├── RSSParser.swift              RSS 2.0 + Atom XML parser (XMLParserDelegate)
    │   ├── Color+Theme.swift            Dark TV colour palette + category colours
    │   └── Extensions.swift             Date/Double/View helpers
    └── Views/
        ├── Intelligence/
        │   ├── IntelligenceFeedView.swift  Category sidebar + card grid + view model
        │   ├── NewsCardView.swift          Individual article card
        │   └── ArticleDetailView.swift     Full article + AI summary + entities
        ├── LiveTV/
        │   ├── LiveTVView.swift            Channel sidebar + player router
        │   ├── ChannelRowView.swift        Single channel row
        │   ├── HLSPlayerView.swift         AVPlayer wrapper (UIViewControllerRepresentable)
        │   └── YouTubePlayerView.swift     YouTube app deep-link launcher
        ├── Map/
        │   └── IntelMapView.swift          MapKit + earthquake pins + detail banner
        ├── Markets/
        │   └── MarketsView.swift           Crypto grid + MarketCardView + view model
        └── Settings/
            └── SettingsView.swift          Keychain key management + source info
```

---

## Frameworks Used

| Framework | Purpose |
|-----------|---------|
| SwiftUI | All UI — TabView, cards, grids, sheets |
| AVKit / AVFoundation | HLS live stream playback |
| MapKit | World map + earthquake annotations |
| NaturalLanguage | On-device entity extraction + language detection |
| Security | Keychain API key storage |
| CoreLocation | CLLocationCoordinate2D for map pins |
| Foundation | URLSession, XMLParser, JSONDecoder, async/await |

No third-party dependencies. No Swift Package Manager packages. Everything is built on Apple frameworks.

---

## Roadmap

### Phase 1 — MVP (current)
- [x] RSS intelligence feed — 30+ direct sources, concurrent fetch, entity extraction
- [x] Live TV — 8 HLS streams (AVPlayer) + 8 YouTube channels (deep link)
- [x] World map — USGS earthquake events, severity-coded pins
- [x] Crypto markets — CoinGecko, 10 coins, no key
- [x] On-device NLP — entity extraction, language detection (NLTagger)
- [x] Cloud AI summaries — Groq (optional, free key)
- [x] Keychain API key management — Settings tab

### Phase 2 — Map Layers + More Data
- [ ] AIS vessel tracking on map (user provides AISStream key)
- [ ] OpenSky aircraft positions on map
- [ ] Conflict events — ACLED, UCDP
- [ ] Military base markers
- [ ] Finnhub stock indices + forex
- [ ] FRED economic indicators
- [ ] NASA FIRMS satellite fire detections
- [ ] Breaking news ticker (top of screen)
- [ ] Country detail view — tap a country on the map for a brief

### Phase 3 — Platform + AI
- [ ] Apple Foundation Models (on-device LLM — when tvOS support arrives)
- [ ] TopShelf extension — breaking news on Apple TV home screen
- [ ] Siri voice search ("Show me news about Ukraine")
- [ ] Core Data — offline cache, persist last fetch across app launches
- [ ] tvOS Focus Engine polish — parallax card effects, sound feedback

---

## Notes

- HLS stream URLs in `LiveChannels.swift` are CDN endpoints that rotate. If a stream stops working, find the new `.m3u8` URL and update the file.
- CoinGecko public API rate limit is ~30 req/min. The 5-minute cache means the app makes at most 1 request per refresh cycle.
- RSS feeds are fetched with a 15-second timeout per feed. Slow or dead feeds don't block the others.
- All services are Swift `actor` types — thread-safe by design, no manual locks or DispatchQueue needed.
- The app works with zero API keys configured. Keys only unlock additional features.
