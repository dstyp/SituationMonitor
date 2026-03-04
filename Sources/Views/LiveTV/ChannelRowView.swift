// ChannelRowView.swift
// SituationMonitor — single channel row in the Live TV sidebar

import SwiftUI

struct ChannelRowView: View {

    let channel: LiveChannel
    let isSelected: Bool

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 14) {

            // Live pulse indicator
            Circle()
                .fill(isSelected ? Color.red : Color.MTSSecondary.opacity(0.4))
                .frame(width: 8, height: 8)
                .overlay(
                    // Pulse ring when selected
                    Circle()
                        .stroke(Color.red.opacity(isSelected ? 0.3 : 0), lineWidth: 2)
                        .scaleEffect(isSelected ? 1.8 : 1)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true),
                                   value: isSelected)
                )

            // Channel info
            VStack(alignment: .leading, spacing: 2) {
                Text(channel.name)
                    .font(.callout)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? .MTSPrimary : .MTSSecondary)
                    .lineLimit(1)

                Text("\(channel.region)  ·  \(channel.language)")
                    .font(.caption2)
                    .foregroundColor(.MTSSecondary)
            }

            Spacer()

            // Stream type badge
            Text(channel.badgeText)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(channel.isHLS ? .green : Color(hex: "#ff0000"))
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(
                    (channel.isHLS ? Color.green : Color(hex: "#ff0000")).opacity(0.15)
                )
                .cornerRadius(5)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            isSelected
                ? Color.MTSAccent.opacity(0.18)
                : isFocused ? Color.MTSBorder.opacity(0.4) : Color.clear
        )
        .cornerRadius(10)
        .padding(.horizontal, 8)
        .focusable()
        .focused($isFocused)
        .scaleEffect(isFocused ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.12), value: isFocused)
    }
}
