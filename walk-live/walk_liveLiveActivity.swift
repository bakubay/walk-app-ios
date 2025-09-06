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
            LockScreenView(context: context)
                .padding()
                .activityBackgroundTint(Color.black.opacity(0.8))
                .foregroundColor(Color.white)
        }
        dynamicIsland: { context in
            // MARK: - Dynamic Island UI
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text("Walking")
                    } icon: {
                        Image(systemName: "figure.walk")
                    }
                    .font(.body.weight(.medium))
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    TimerView(context: context, font: .title3, weight: .semibold)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    LiveProgressView(context: context)
                }
            } compactLeading: {
                Image(systemName: "figure.walk")
                    .foregroundColor(Color(hex: "#317039")) // Emerald Green from theme
            } compactTrailing: {
                TimerView(context: context, font: .caption, weight: .medium)
            } minimal: {
                Image(systemName: "figure.walk")
                    .foregroundColor(Color(hex: "#317039")) // Emerald Green from theme
            }
            .widgetURL(URL(string: "walk://workout-in-progress"))
            .keylineTint(Color(hex: "#317039")) // Emerald Green from theme
        }
    }
}

// MARK: - Reusable Views

private struct LockScreenView: View {
    let context: ActivityViewContext<walk_liveAttributes>

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label {
                    Text("Interval Walking")
                } icon: {
                    Image(systemName: "figure.walk")
                }
                .font(.body.weight(.medium))

                Spacer()

                Text("In Progress")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(Color(hex: "#317039"))
            }
        }
    }
}

private struct TimerView: View {
    let context: ActivityViewContext<walk_liveAttributes>
    var font: Font = .body
    var weight: Font.Weight = .regular

    var body: some View {
        Text("On Track")
            .font(font.weight(weight))
    }
}

private struct LiveProgressView: View {
    let context: ActivityViewContext<walk_liveAttributes>

    var body: some View {
        // This view is no longer a progress bar.
        // It can be a simple text element or an empty view.
        Text(context.state.isPaused ? "Paused" : "Walking...")
            .font(.caption)
            .foregroundColor(.secondary)
    }
}


// MARK: - Preview Provider
#Preview("Live Activity", as: .content, using: walk_liveAttributes.preview) {
   walk_liveLiveActivity()
} contentStates: {
    walk_liveAttributes.ContentState(isPaused: false)
    walk_liveAttributes.ContentState(isPaused: true)
}

// Add a preview instance to the attributes for easier previewing
extension walk_liveAttributes {
    static var preview: walk_liveAttributes {
        walk_liveAttributes(name: "Interval Walking", intervalDuration: 180, totalIntervals: 10)
    }
}
