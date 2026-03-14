// SettingsView.swift
// SituationMonitor — API key management + app configuration
//
// API keys are stored securely in Keychain — never UserDefaults.
// All keys are optional — the app degrades gracefully when absent.
// Text entry uses the tvOS on-screen keyboard (or Siri dictation).

import SwiftUI

struct SettingsView: View {

    // MARK: - State

    @State private var keys: [KeychainKey: String] = [:]
    @State private var showSavedConfirmation = false

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    appHeader
                    apiKeysSection
                    freeSourcesSection
                    aboutSection
                }
                .padding(.horizontal, 80)
                .padding(.vertical, 40)
            }
            .background(Color.MTSBackground)
            .navigationTitle("Settings")
        }
        .onAppear { loadKeys() }
    }

    // MARK: - Sections

    private var appHeader: some View {
        HStack(spacing: 24) {
            Image(systemName: "globe.americas.fill")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(colors: [.MTSAccent, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text("SituationMonitor")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.MTSPrimary)
                Text("Real-time global intelligence dashboard")
                    .font(.callout)
                    .foregroundColor(.MTSSecondary)
                Text("v\(AppConstants.appVersion)  ·  \(AppConstants.platformName)")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }
        }
        .padding(32)
        .background(Color.MTSSurface)
        .cornerRadius(20)
    }

    private var apiKeysSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(
                "Optional API Keys",
                subtitle: "Unlock additional data sources. All keys stored securely in Keychain.",
                image: "key.fill"
            )

            VStack(spacing: 16) {
                // Groq — AI summaries
                APIKeyRow(
                    keychainKey: .groqAPIKey,
                    value: binding(for: .groqAPIKey),
                    icon: "sparkles",
                    accentColor: .MTSAccent
                )
                // Finnhub — markets
                APIKeyRow(
                    keychainKey: .finnhubAPIKey,
                    value: binding(for: .finnhubAPIKey),
                    icon: "chart.line.uptrend.xyaxis",
                    accentColor: .MTSEconomic
                )
                // FRED — economic indicators
                APIKeyRow(
                    keychainKey: .fredAPIKey,
                    value: binding(for: .fredAPIKey),
                    icon: "building.columns",
                    accentColor: .MTSEconomic
                )
                // AISStream — vessel tracking
                APIKeyRow(
                    keychainKey: .aisStreamKey,
                    value: binding(for: .aisStreamKey),
                    icon: "ferry.fill",
                    accentColor: .blue
                )
                // NASA FIRMS — satellite fires
                APIKeyRow(
                    keychainKey: .nasaFirmsKey,
                    value: binding(for: .nasaFirmsKey),
                    icon: "flame.fill",
                    accentColor: .orange
                )
            }

            // Save button
            Button { saveKeys() } label: {
                HStack {
                    Spacer()
                    Label(
                        showSavedConfirmation ? "Saved to Keychain ✓" : "Save API Keys",
                        systemImage: showSavedConfirmation ? "checkmark.circle.fill" : "key.fill"
                    )
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    Spacer()
                }
                .padding(.vertical, 16)
                .background(showSavedConfirmation ? Color.green : Color.MTSAccent)
                .cornerRadius(12)
            }
            .animation(.easeInOut(duration: 0.2), value: showSavedConfirmation)
        }
    }

    private var freeSourcesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(
                "Always Free — No Key Required",
                subtitle: "Active data sources used without authentication.",
                image: "checkmark.shield.fill"
            )

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 16
            ) {
                FreeSourceCard(name: "USGS Earthquakes",  detail: "earthquake.usgs.gov",          icon: "waveform.path.ecg",      color: .MTSSeverityStrong)
                FreeSourceCard(name: "NASA EONET",        detail: "Natural events feed",          icon: "globe.americas",         color: .MTSClimate)
                FreeSourceCard(name: "Open-Meteo",        detail: "Weather alerts & climate",     icon: "cloud.sun.fill",         color: .MTSClimate)
                FreeSourceCard(name: "CoinGecko",         detail: "Cryptocurrency prices",        icon: "bitcoinsign.circle",     color: .MTSEconomic)
                FreeSourceCard(name: "OpenSky Network",   detail: "Aircraft positions",           icon: "airplane",               color: .blue)
                FreeSourceCard(name: "20+ RSS Feeds",     detail: "Reuters, BBC, Al Jazeera…",   icon: "newspaper.fill",         color: .MTSAccent)
            }
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("About", subtitle: nil, image: "info.circle.fill")

            VStack(alignment: .leading, spacing: 10) {
                infoRow("Data sources", "Direct from origin — no proxy server")
                infoRow("AI summaries", "On-device NLTagger + optional Groq cloud")
                infoRow("Live TV (HLS)", "AVPlayer native — DW, France24, TRT, CBS, Sky")
                infoRow("Live TV (YT)",  "WKWebView iframe — YouTube ToS compliant")
                infoRow("Maps",          "MapKit — seismic events, Phase 2: conflict, vessels")
                infoRow("Privacy",       "All keys stored in Keychain. No analytics.")
            }
            .padding(24)
            .background(Color.MTSSurface)
            .cornerRadius(16)
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String, subtitle: String?, image: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: image).foregroundColor(.MTSAccent)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title3).fontWeight(.bold).foregroundColor(.MTSPrimary)
                if let sub = subtitle {
                    Text(sub).font(.caption).foregroundColor(.MTSSecondary)
                }
            }
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.callout).foregroundColor(.MTSSecondary).frame(width: 200, alignment: .leading)
            Text(value).font(.callout).foregroundColor(.MTSPrimary)
        }
    }

    private func binding(for key: KeychainKey) -> Binding<String> {
        Binding(
            get: { keys[key] ?? "" },
            set: { keys[key] = $0 }
        )
    }

    private func loadKeys() {
        for key in KeychainKey.allCases {
            keys[key] = KeychainService.load(key: key) ?? ""
        }
    }

    private func saveKeys() {
        for (key, value) in keys {
            KeychainService.saveOrDelete(key: key, value: value)
        }
        withAnimation { showSavedConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { showSavedConfirmation = false }
        }
    }
}

// MARK: - API Key Row

private struct APIKeyRow: View {

    let keychainKey: KeychainKey
    @Binding var value: String
    let icon: String
    let accentColor: Color

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 20) {
            // Icon
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(accentColor)
                .frame(width: 36)

            // Labels
            VStack(alignment: .leading, spacing: 3) {
                Text(keychainKey.displayName)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(.MTSPrimary)
                Text(keychainKey.description)
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }

            Spacer()

            // Key status / input
            if value.isEmpty {
                Text("Not set")
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
                    .italic()
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.callout)
                    Text("Configured")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }

            // TextField (tvOS shows keyboard on focus)
            TextField(keychainKey.isPassword ? "Enter key…" : "Enter value…", text: $value)
                .textFieldStyle(.plain)
                .font(.caption)
                .foregroundColor(.MTSSecondary)
                .frame(width: 220)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.MTSBackground)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isFocused ? Color.MTSAccent : Color.MTSBorder, lineWidth: 1)
                )
                .focused($isFocused)
        }
        .padding(20)
        .background(Color.MTSSurface)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.MTSBorder, lineWidth: 1)
        )
    }
}

// MARK: - Free Source Card

private struct FreeSourceCard: View {
    let name: String
    let detail: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.callout).fontWeight(.semibold).foregroundColor(.MTSPrimary)
                Text(detail).font(.caption).foregroundColor(.MTSSecondary)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.callout)
        }
        .padding(16)
        .background(Color.MTSSurface)
        .cornerRadius(12)
    }
}
