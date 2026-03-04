// SituationMonitorApp.swift
// SituationMonitor — app entry point

import SwiftUI

@main
struct SituationMonitor: App {

    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                // Force dark appearance — this app is designed for dark rooms
                .preferredColorScheme(.dark)
                .onAppear {
                    // Prevent Apple TV from activating the screen saver while
                    // live streams are playing.
                    UIApplication.shared.isIdleTimerDisabled = true
                }
        }
    }
}
