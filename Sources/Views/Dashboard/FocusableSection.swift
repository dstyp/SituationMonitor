// FocusableSection.swift
// SituationMonitor — Two-level tvOS D-pad navigation wrapper
//
// Level 1: D-pad moves focus between panel entry buttons. Each panel shows a
//          red border outline when its entry button is focused.
// Level 2: Pressing Select (Enter) activates a panel.  Inner controls become
//          interactive and the focus graph opens up inside the section.
//          Red border remains lit.  Pressing Menu (Back) pops back to Level 1.
//
// Usage in DashboardView:
//   @State private var activePanel: DashboardPanel? = nil
//
//   FocusableSection(panel: .liveNews, activePanel: $activePanel) {
//       LiveNewsMiniPanel(selectedChannel: $vm.selectedChannel)
//   }

import SwiftUI

// MARK: - Panel identifiers

enum DashboardPanel: Hashable {
    case topBar
    case liveNews
    case webcams
    case insights
}

// MARK: - Focusable Section Wrapper

struct FocusableSection<Content: View>: View {

    let panel: DashboardPanel
    let focusNamespace: Namespace.ID
    let prefersDefaultFocus: Bool
    let cornerRadius: CGFloat
    @Binding var activePanel: DashboardPanel?
    @ViewBuilder let content: () -> Content

    @FocusState private var entryFocused: Bool

    private var isActive:     Bool { activePanel == panel }
    private var borderActive: Bool { entryFocused || isActive }

    var body: some View {
        ZStack {
            // Inner content — removed from tvOS focus graph when not active
            // so D-pad cannot reach inner controls until the user enters.
            content()
                .disabled(!isActive)
                #if os(tvOS)
                .focusSection()
                #endif

            // Transparent entry button: covers the whole panel at Level 1.
            // This is the only focusable element in the panel until Select is pressed.
            if !isActive {
                Button {
                    activePanel = panel
                } label: {
                    Rectangle().fill(Color.clear)
                }
                .buttonStyle(.plain)
                .focused($entryFocused)
                .focusEffectDisabled()
                #if os(tvOS)
                .prefersDefaultFocus(prefersDefaultFocus, in: focusNamespace)
                #endif
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(borderActive ? Color.white.opacity(0.26) : Color.clear, lineWidth: 1.25)
                .animation(.easeInOut(duration: 0.15), value: borderActive)
        )
        .background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(borderActive ? Color.white.opacity(0.035) : Color.clear)
                .animation(.easeInOut(duration: 0.15), value: borderActive)
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        // Menu / Back pressed while inside section → exit to Level 1
        #if os(tvOS)
        .onExitCommand {
            guard isActive else { return }
            activePanel = nil
        }
        #endif
    }
}
