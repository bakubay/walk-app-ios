//
//  WorkoutView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            // Timer Display
            TimelineView(.periodic(from: .now, by: 0.1)) { context in
                VStack(spacing: 20) {
                    Text("Interval \(manager.currentInterval) of \(manager.getTotalIntervals())")
                        .font(.title2)
                        .foregroundColor(Theme.champagneGold)

                    Text(manager.currentIntervalType)
                        .font(.largeTitle)
                        .foregroundColor(manager.currentIntervalType == "Fast" ? Theme.accentRed : Theme.champagneGold)

                    let timeToDisplay = calculateTimeToDisplay(contextDate: context.date)
                    Text(formatTime(timeToDisplay))
                        .font(.system(size: 72, weight: .bold, design: .monospaced))
                        .foregroundColor(manager.isWorkoutActive ? Theme.primaryText : Theme.champagneGold)

                    if manager.isPaused {
                        Text("PAUSED")
                            .font(.title)
                            .foregroundColor(Theme.State.warning)
                    }
                }
            }

            Spacer()

            // Control Buttons
            VStack(spacing: 20) {
                HStack(spacing: 20) {
                    Button(action: {
                        if manager.isPaused {
                            manager.resumeWorkout()
                        } else {
                            manager.pauseWorkout()
                        }
                    }) {
                        Text(manager.isPaused ? "Resume" : "Pause")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(manager.isPaused ? Theme.sapphireBlue : Theme.champagneGold)
                            .cornerRadius(12)
                    }

                    Button(action: {
                        manager.stopWorkout()
                        dismiss() // Dismiss the view when workout is stopped
                    }) {
                        Text("Stop")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.Button.destructive)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .navigationBarBackButtonHidden(true) // Hide the back button
    }

    private func calculateTimeToDisplay(contextDate: Date) -> TimeInterval {
        if manager.isPaused {
            return manager.timeRemaining
        }
        
        guard let endDate = manager.intervalEndDate else {
            return manager.timeRemaining
        }
        
        return max(0, endDate.timeIntervalSince(contextDate))
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let time = max(0, time)
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    WorkoutView()
        .environmentObject(WorkoutSessionManager.shared)
}
