//
//  DashboardBottomBar.swift
//  SituationMonitor
//

import SwiftUI

struct DashboardBottomBar: View {
    var body: some View {
        HStack(spacing: 0) {
            
                HStack(spacing: 10) {
                    // Red live indicator dot
                    Circle()
                        .fill(Color.red)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .fill(Color.red.opacity(0.3))
                                .frame(width: 22, height: 22)
                        )

                    Text("BREAKING")
                        .font(.system(size: 22, weight: .black, design: .monospaced))
                        .foregroundColor(.MTSPrimary)
                        .kerning(3)
                        .italic()

                    // LIVE badge
                    Text("NEWS")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.red)
                        .cornerRadius(4)
                        .italic()
                }
            Spacer()

//            // ── Centre: title + DEFCON pizza index ───────────────────────
//            centerSection
//                .frame(maxWidth: .infinity)

            Spacer()

//            // ── Right: tab navigation chips ───────────────────────────────
//            rightSection
//                .padding(.trailing, 8)
//                .frame(width: 278, alignment: .trailing)
        }
        .frame(maxWidth: .infinity)
    }
    
    
}
