//
//  SettingsView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @StateObject private var viewModel: SettingsViewModel

    // We need a separate init to work with EnvironmentObject
    init() {
        // This is a bit of a workaround to initialize StateObject from an EnvironmentObject
        // In a real app, you might use a more advanced dependency injection pattern
        let manager = WorkoutSessionManager.shared
        _viewModel = StateObject(wrappedValue: SettingsViewModel(manager: manager))
    }

    var body: some View {
        NavigationView {
            Form {
                // Section for Interval Duration
                Section(header: Text("Interval Duration")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(Int(viewModel.intervalDurationMinutes)) min \(Int((viewModel.intervalDurationMinutes * 60).truncatingRemainder(dividingBy: 60))) sec")
                            .font(.headline)
                        
                        Slider(value: $viewModel.intervalDurationMinutes, in: 0.5...10, step: 0.5) {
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
                    Stepper(value: $viewModel.totalIntervals, in: 1...30) {
                        Text("\(viewModel.totalIntervals) intervals")
                            .font(.headline)
                    }
                    .padding(.vertical, 8)
                }
                
                // Save button as a section
                Section {
                    Button(action: {
                        viewModel.save()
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
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(WorkoutSessionManager.shared)
}