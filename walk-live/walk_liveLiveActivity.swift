//
//  walk_liveLiveActivity.swift
//  walk-live
//
//  Created by mac on 31.08.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

// Updated ActivityAttributes to include timeRemaining and other workout data


struct walk_liveLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: walk_liveAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack(alignment: .leading, spacing: 8) {
                Text(context.attributes.name)
                    .font(.headline)
                    .foregroundColor(.gray)

                HStack(spacing: 4) {
                    Text("Interval")
                    Text("\(context.state.currentInterval) / \(context.state.totalIntervals)")
                        .bold()
                }
                .font(.subheadline)
                
                // Display the timer
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .foregroundColor(.blue)
                    if context.state.isPaused {
                        let minutes = Int(context.state.timeRemaining) / 60
                        let seconds = Int(context.state.timeRemaining) % 60
                        Text(String(format: "%02d:%02d", minutes, seconds))
                            .font(.title)
                            .fontWeight(.heavy)
                            .monospacedDigit()
                            .contentTransition(.numericText())
                    } else {
                        Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                            .font(.title)
                            .fontWeight(.heavy)
                            .monospacedDigit()
                    }
                }
                .padding(.top, 4)
            }
            .padding()
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 4) {
                        Text("Int.")
                            .font(.headline)
                        Text("\(context.state.currentInterval)")
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Label {
                        if context.state.isPaused {
                            let minutes = Int(context.state.timeRemaining) / 60
                            let seconds = Int(context.state.timeRemaining) % 60
                            Text(String(format: "%02d:%02d", minutes, seconds))
                                .font(.title)
                                .fontWeight(.bold)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                        } else {
                            Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                                .font(.title)
                                .fontWeight(.bold)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                        }
                    } icon: {
                        Image(systemName: "timer")
                    }
                    .frame(width: 100, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    // Display a progress bar for the current interval
                    let totalDuration = Double(context.attributes.intervalDuration)
                    let remainingTime = Double(context.state.timeRemaining)
                    let progress = (totalDuration - remainingTime) / totalDuration
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .tint(.blue)
                }
            } compactLeading: {
                Text(context.state.emoji)
                    .font(.caption)
            } compactTrailing: {
                if context.state.isPaused {
                    let minutes = Int(context.state.timeRemaining) / 60
                    let seconds = Int(context.state.timeRemaining) % 60
                    Text(String(format: "%02d:%02d", minutes, seconds))
                        .font(.caption)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                } else {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .font(.caption)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "walk://workout-in-progress"))
            .keylineTint(Color.blue)
        }
    }
}

// NOTE: You'll need to update the preview providers to match the new ContentState properties.
// Example:
// #Preview("Notification", as: .content, using: walk_liveAttributes.preview) {
//     walk_liveLiveActivity()
// } contentStates: {
//     walk_liveAttributes.ContentState(emoji: "🏃‍♂️", timeRemaining: 120, currentInterval: 1, totalIntervals: 10)
//     walk_liveAttributes.ContentState(emoji: "⏸️", timeRemaining: 60, currentInterval: 2, totalIntervals: 10)
// }
