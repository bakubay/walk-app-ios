//
//  walk_liveLiveActivity.swift
//  walk-live
//
//  Created by mac on 31.08.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct walk_liveLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: walk_liveAttributes.self) { context in
            // MARK: - Lock Screen / Banner UI
            VStack(spacing: 12) {
                HStack {
                    Label {
                        Text("Interval \(context.state.currentInterval)/\(context.state.totalIntervals)")
                    } icon: {
                        Image(systemName: "figure.walk")
                    }
                    .font(.body.weight(.medium))

                    Spacer()

                    TimerView(endDate: context.state.endDate, isPaused: context.state.isPaused, timeRemaining: context.state.timeRemaining, font: .title3, weight: .semibold)
                }
                    
                let progress = calculateProgress(context: context)
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(Color(hex: "#317039")) // Emerald Green from theme
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.8))
            .foregroundColor(Color.white)

        } dynamicIsland: { context in
            // MARK: - Dynamic Island UI
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text("\(context.state.currentInterval)/\(context.state.totalIntervals)")
                    } icon: {
                        Image(systemName: "figure.walk")
                    }
                    .font(.body.weight(.medium))
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    TimerView(endDate: context.state.endDate, isPaused: context.state.isPaused, timeRemaining: context.state.timeRemaining, font: .title3, weight: .semibold)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    let progress = calculateProgress(context: context)
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .tint(Color(hex: "#317039")) // Emerald Green from theme
                }
            } compactLeading: {
                Image(systemName: "figure.walk")
                    .foregroundColor(Color(hex: "#317039")) // Emerald Green from theme
            } compactTrailing: {
                TimerView(endDate: context.state.endDate, isPaused: context.state.isPaused, timeRemaining: context.state.timeRemaining, font: .caption, weight: .medium)
            } minimal: {
                Image(systemName: "figure.walk")
                    .foregroundColor(Color(hex: "#317039")) // Emerald Green from theme
            }
            .widgetURL(URL(string: "walk://workout-in-progress"))
            .keylineTint(Color(hex: "#317039")) // Emerald Green from theme
        }
    }
    
    private func calculateProgress(context: ActivityViewContext<walk_liveAttributes>) -> Double {
        let totalDuration = context.attributes.intervalDuration
        guard totalDuration > 0 else { return 0 }
        let remainingTime = context.state.timeRemaining
        return (totalDuration - remainingTime) / totalDuration
    }
}

// MARK: - Reusable Timer View
private struct TimerView: View {
    let endDate: Date
    let isPaused: Bool
    let timeRemaining: TimeInterval
    let font: Font
    let weight: Font.Weight

    var body: some View {
        Group {
            if isPaused {
                let minutes = Int(timeRemaining) / 60
                let seconds = Int(timeRemaining) % 60
                Text(String(format: "%02d:%02d", minutes, seconds))
            } else {
                Text(timerInterval: Date()...endDate, countsDown: true)
            }
        }
        .font(font.monospacedDigit().weight(weight))
        .contentTransition(.numericText())
    }
}

// MARK: - Preview Provider
// This provides a working preview in Xcode, which is crucial for UI development.
#Preview("Live Activity", as: .content, using: walk_liveAttributes.preview) {
   walk_liveLiveActivity()
} contentStates: {
    walk_liveAttributes.ContentState(
        emoji: "🏃‍♂️",
        timeRemaining: 150,
        currentInterval: 1,
        totalIntervals: 10,
        isPaused: false,
        endDate: Date().addingTimeInterval(150)
    )
    walk_liveAttributes.ContentState(
        emoji: "⏸️",
        timeRemaining: 90,
        currentInterval: 2,
        totalIntervals: 10,
        isPaused: true,
        endDate: Date().addingTimeInterval(90) // This would be nil in reality, but needed for preview
    )
}

// Add a preview instance to the attributes for easier previewing
extension walk_liveAttributes {
    static var preview: walk_liveAttributes {
        walk_liveAttributes(name: "Interval Walking", intervalDuration: 180)
    }
}
