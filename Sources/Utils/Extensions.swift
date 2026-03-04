// Extensions.swift
// SituationMonitor — shared convenience extensions

import Foundation
import SwiftUI

// MARK: - Date

extension Date {
    /// Full device-local date + time string for the Dashboard top bar clock.
    /// Example: "MONDAY MARCH 02, 2026   23:00:01 CET"
    var localDisplayString: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE MMMM dd yyyy"
        fmt.timeZone   = .autoupdatingCurrent
        fmt.locale     = Locale(identifier: "en_US_POSIX")
        let dateString = fmt.string(from: self).uppercased()

        fmt.dateFormat = "HH:mm:ss"
        let timeString = fmt.string(from: self)

        let timeZoneLabel = fmt.timeZone.abbreviation(for: self) ?? fmt.timeZone.identifier
        return "\(dateString)   \(timeString) \(timeZoneLabel.uppercased())"
    }

    /// Human-readable relative time string suitable for TV display
    var relativeString: String {
        let diff = Date().timeIntervalSince(self)
        switch diff {
        case ..<60:        return "Just now"
        case 60..<3600:    return "\(Int(diff / 60))m ago"
        case 3600..<86400: return "\(Int(diff / 3600))h ago"
        default:           return "\(Int(diff / 86400))d ago"
        }
    }

    /// Short formatted date for detail views
    var shortFormatted: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: self)
    }
}

// MARK: - Double (Formatting)

extension Double {
    /// USD currency string with appropriate decimal places
    var currencyString: String {
        let fmt = NumberFormatter()
        fmt.numberStyle = .currency
        fmt.currencyCode = "USD"
        fmt.maximumFractionDigits = self >= 1 ? 2 : 6
        fmt.minimumFractionDigits = 2
        return fmt.string(from: NSNumber(value: self)) ?? "$\(self)"
    }

    /// Compact large numbers — e.g. 1.2B, 340M, 5.6K
    var compactString: String {
        switch abs(self) {
        case 1_000_000_000...: return String(format: "%.1fB", self / 1_000_000_000)
        case 1_000_000...:     return String(format: "%.1fM", self / 1_000_000)
        case 1_000...:         return String(format: "%.1fK", self / 1_000)
        default:               return String(format: "%.0f", self)
        }
    }
}

// MARK: - View Helpers (tvOS focus)

extension View {
    /// Standard SituationMonitor card focus style.
    /// Applies a blue border + subtle scale when the card is focused.
    func MTSCardFocus(_ isFocused: Bool) -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isFocused ? Color.MTSAccent : Color.MTSBorder,
                            lineWidth: isFocused ? 3 : 1)
            )
            .scaleEffect(isFocused ? 1.04 : 1.0)
            .shadow(color: isFocused ? Color.MTSAccent.opacity(0.4) : .clear,
                    radius: isFocused ? 16 : 0)
            .animation(.easeInOut(duration: 0.15), value: isFocused)
    }

    /// LIVE badge for streams
    func liveBadge() -> some View {
        self.overlay(alignment: .topLeading) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 8, height: 8)
                Text("LIVE")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.75))
            .cornerRadius(16)
            .padding(16)
        }
    }
}

// MARK: - String

extension String {
    /// Truncate to a max character count, appending ellipsis
    func truncated(to length: Int) -> String {
        guard count > length else { return self }
        return String(prefix(length)) + "…"
    }
}
