//
//  SettingsView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager

    // Local state for editing settings
    @State private var intervalDurationMinutes: Double = 0.0
    @State private var totalIntervals: Int = 0

    var body: some View {
        NavigationView {
            Form {
                // Section for Interval Duration
                Section(header: Text("Interval Duration")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(Int(intervalDurationMinutes)) min \(Int((intervalDurationMinutes * 60).truncatingRemainder(dividingBy: 60))) sec")
                            .font(.headline)

                        Slider(value: $intervalDurationMinutes, in: 0.5...10, step: 0.5) {
                            Text("Duration")
                        } minimumValueLabel: {
                            Text("30s")
                        } maximumValueLabel: {
                            Text("10m")
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Section for Total Intervals
                Section(header: Text("Number of Intervals")) {
                    Stepper(value: $totalIntervals, in: 1...30) {
                        Text("\(totalIntervals) intervals")
                            .font(.headline)
                    }
                    .padding(.vertical, 8)
                }

                // Save button as a section
                Section {
                    Button(action: {
                        // Save the local state back to the manager
                        let durationInSeconds = intervalDurationMinutes * 60
                        manager.updateWorkoutSettings(duration: durationInSeconds, intervals: totalIntervals)
                        // Optional: Add some user feedback, like a confirmation message
                    }) {
                        Text("Save Settings")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(Theme.Button.primary)
                    }
                }

                // Add a footer explaining why settings might be disabled
                Section {
                    if manager.isWorkoutActive {
                        Text("Workout settings cannot be changed while a workout is in progress.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .disabled(manager.isWorkoutActive) // Disable the entire form if a workout is active
            .navigationTitle("Settings")
            .onAppear(perform: loadSettings)
        }
    }

    private func loadSettings() {
        // Load settings from the manager into local state when the view appears
        self.intervalDurationMinutes = manager.getIntervalDuration() / 60
        self.totalIntervals = manager.getTotalIntervals()
    }
}

#Preview {
    SettingsView()
        .environmentObject(WorkoutSessionManager.shared)
}