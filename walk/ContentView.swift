//
//  ContentView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @StateObject private var manager = WorkoutSessionManager.shared
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutRecord.date, order: .reverse) private var workouts: [WorkoutRecord]
    
    @State private var showHistory = false

    var body: some View {
        VStack(spacing: 20) {
            // Header with History Button
            HStack {
                Spacer()
                Button(action: {
                    showHistory = true
                }) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.bottom, 10)

            // Stats View
            if !workouts.isEmpty {
                StatsView(workouts: workouts)
            }

            Spacer()

            // Timer Display
            TimelineView(.periodic(from: .now, by: 0.1)) { context in
                VStack(spacing: 20) {
                    Text("Interval \(manager.currentInterval)")
                        .font(.title2)
                        .foregroundColor(.secondary)

                    let timeToDisplay = calculateTimeToDisplay(contextDate: context.date)
                    Text(formatTime(timeToDisplay))
                        .font(.system(size: 72, weight: .bold, design: .monospaced))
                        .foregroundColor(manager.isWorkoutActive ? .primary : .secondary)

                    if manager.isPaused {
                        Text("PAUSED")
                            .font(.title)
                            .foregroundColor(.orange)
                    }
                }
            }

            Spacer()

            // Control Buttons
            VStack(spacing: 20) {
                if !manager.isWorkoutActive {
                    Button(action: {
                        manager.startWorkout()
                    }) {
                        Text("Start Workout")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                } else {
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
                                .background(manager.isPaused ? Color.blue : Color.orange)
                                .cornerRadius(12)
                        }

                        Button(action: {
                            manager.stopWorkout()
                        }) {
                            Text("Stop")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            
            // Debug section at the bottom
            VStack(spacing: 8) {
                Text("Debug Info:")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("Active: \(manager.isWorkoutActive ? "YES" : "NO") | Paused: \(manager.isPaused ? "YES" : "NO")")
                    .font(.caption2)
                    .foregroundColor(.blue)

                // Quick Test Buttons
                HStack(spacing: 15) {
                    Button(action: {
                        manager.setIntervalDuration(10) // 10 seconds for testing
                    }) {
                        Text("10s Test")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.purple)
                            .cornerRadius(6)
                    }

                    Button(action: {
                        manager.setIntervalDuration(180) // Back to 3 minutes
                    }) {
                        Text("3min Normal")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green)
                            .cornerRadius(6)
                    }
                }
            }
            .padding(.top, 20)
        }
        .padding()
        .sheet(isPresented: $showHistory) {
            HistoryView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .workoutCompleted)) { notification in
            saveWorkout(notification: notification)
        }
    }

    private func saveWorkout(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let totalIntervals = userInfo["totalIntervals"] as? Int,
              let intervalDuration = userInfo["intervalDuration"] as? TimeInterval,
              let date = userInfo["date"] as? Date else {
            return
        }
        
        let newRecord = WorkoutRecord(
            date: date,
            totalIntervals: totalIntervals,
            intervalDuration: intervalDuration
        )
        
        modelContext.insert(newRecord)
        print("✅ Workout record saved to database.")
    }

    private func calculateTimeToDisplay(contextDate: Date) -> TimeInterval {
        if manager.isPaused {
            return manager.timeRemaining
        }
        
        if !manager.isWorkoutActive {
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
    ContentView()
        .modelContainer(for: WorkoutRecord.self, inMemory: true)
}
