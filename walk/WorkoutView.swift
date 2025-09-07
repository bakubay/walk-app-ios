//
//  WorkoutView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct WorkoutView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @EnvironmentObject private var muteManager: MuteManager
    @Environment(\.dismiss) private var dismiss
    @State private var showOnboarding = false

    var body: some View {
        VStack(spacing: 0) {
            // Header with streak and help button
            HStack {
                if currentStreak > 0 {
                    StreakIndicator(streak: currentStreak)
                } else {
                    Spacer()
                }

                Spacer()

                Button(action: {
                    showOnboarding = true
                }) {
                    Image(systemName: "questionmark.circle")
                        .font(.title2)
                        .foregroundColor(Theme.primary)
                }
            }
            .padding(.horizontal, Theme.Spacing.section)
            .padding(.top, Theme.Spacing.compact)

            Spacer()

            // Main workout interface
            VStack(spacing: Theme.Spacing.section) {
                if !manager.isWorkoutActive {
                    // Start workout state
                    StartWorkoutView()
                } else {
                    // Active workout state
                    ActiveWorkoutView()
                }
            }

            Spacer()

            // Control buttons
            if manager.isWorkoutActive {
                WorkoutControlsView()
            } else {
                Button("Start Workout") {
                    manager.startWorkout()
                }
                .buttonStyle(LargeWorkoutButtonStyle())
                .padding(.horizontal, Theme.Spacing.section)
                .padding(.bottom, Theme.Spacing.section)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .sheet(isPresented: $showOnboarding) {
            OnboardingView()
        }
    }

    @Query(sort: \WorkoutRecord.date, order: .reverse) private var allWorkouts: [WorkoutRecord]
    private var currentStreak: Int {
        guard !allWorkouts.isEmpty else { return 0 }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let workoutDays = Set(allWorkouts.map { calendar.startOfDay(for: $0.date) })

        var streak = 0
        var dateToCheck = today

        if !workoutDays.contains(today) {
            dateToCheck = calendar.date(byAdding: .day, value: -1, to: today)!
            if !workoutDays.contains(dateToCheck) {
                return 0
            }
        }

        while workoutDays.contains(dateToCheck) {
            streak += 1
            dateToCheck = calendar.date(byAdding: .day, value: -1, to: dateToCheck)!
        }
        
        return streak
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

// MARK: - Subviews

struct StreakIndicator: View {
    let streak: Int
    
    var body: some View {
        HStack(spacing: Theme.Spacing.compact) {
            Image(systemName: "flame.fill")
                .foregroundColor(Theme.secondary)
            Text("\(streak) day streak")
                .font(.headline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, Theme.Spacing.item)
        .padding(.vertical, Theme.Spacing.compact)
        .background(Theme.backgroundSecondary.opacity(0.5))
        .cornerRadius(12)
    }
}

struct StartWorkoutView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @EnvironmentObject private var muteManager: MuteManager

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            ProgressCirclesView()
            
            NotStartedTimerView()
            
            VStack(spacing: Theme.Spacing.compact) {
                // Silent mode warning - shows before workout starts
                if muteManager.isMute {
                    HStack(spacing: Theme.Spacing.compact) {
                        Image(systemName: "speaker.slash.fill")
                            .foregroundColor(Theme.warning)
                        Text("Phone is on Silent Mode")
                            .font(.callout)
                            .foregroundColor(Theme.warning)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, Theme.Spacing.item)
                    .padding(.vertical, Theme.Spacing.compact)
                    .background(Theme.warning.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.top, Theme.Spacing.compact)
                }

                Text("Let's go")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.error)

                Text("PAUSED")
                    .font(.title)
                    .foregroundColor(Theme.warning)
                    .padding(.top, Theme.Spacing.compact)
                    .opacity(0)

            }
        }
    }
}

struct ActiveWorkoutView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @EnvironmentObject private var muteManager: MuteManager

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            ProgressCirclesView()

            CircularTimerView()

            VStack(spacing: Theme.Spacing.compact) {
                // Silent mode warning - shows during workout
                if muteManager.isMute {
                    HStack(spacing: Theme.Spacing.compact) {
                        Image(systemName: "speaker.slash.fill")
                            .foregroundColor(Theme.warning)
                        Text("Phone is on Silent Mode")
                            .font(.callout)
                            .foregroundColor(Theme.warning)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, Theme.Spacing.item)
                    .padding(.vertical, Theme.Spacing.compact)
                    .background(Theme.warning.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.top, Theme.Spacing.compact)
                }

                Text(manager.currentIntervalType)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(manager.currentIntervalType == "Fast" ? Theme.error : Theme.primary)

                Text("PAUSED")
                    .font(.title)
                    .foregroundColor(Theme.warning)
                    .padding(.top, Theme.Spacing.compact)
                    .opacity(manager.isPaused ? 1 : 0)

            }
        }
    }
}

struct ProgressCirclesView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager

    private var completedIntervals: Int {
        max(0, manager.currentInterval - 1)
    }

    private func getIntervalType(for interval: Int) -> String {
        // Mirror the logic from WorkoutSessionManager
        return interval % 2 == 1 ? "Slow" : "Fast"
    }

    private func getFillColor(for interval: Int) -> Color {
        if interval < manager.currentInterval {
            // Completed intervals - use type-specific colors
            let intervalType = getIntervalType(for: interval)
            return intervalType == "Slow" ? Color.green : Color.red
        } else if interval == manager.currentInterval {
            // Current interval - gray
            return Color.gray.opacity(0.5)
        } else {
            // Upcoming intervals - unfilled
            return Theme.backgroundSecondary
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.compact) {
            // Interval counter - always show at the top
            Text("Interval \(manager.currentInterval) of \(manager.getTotalIntervals())")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.secondary)
                .padding(.horizontal, Theme.Spacing.item)
                .padding(.vertical, Theme.Spacing.compact)
                .background(Theme.backgroundSecondary.opacity(0.5))
                .cornerRadius(12)

            // Interval circles
            HStack(spacing: Theme.Spacing.compact) {
                ForEach(1...manager.getTotalIntervals(), id: \.self) { interval in
                    Circle()
                        .fill(getFillColor(for: interval))
                        .frame(width: 20, height: 20)
                        .overlay(
                            Circle()
                                .stroke(Theme.secondary, lineWidth: 2)
                        )
                        .scaleEffect(interval == manager.currentInterval ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: manager.currentInterval)
                }
            }
            .padding(.horizontal, Theme.Spacing.section)
        }
    }
}

struct CircularTimerView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { (context: TimelineViewDefaultContext) in
            let timeToDisplay = calculateTimeToDisplay(contextDate: context.date)
            let progress = 1.0 - (timeToDisplay / manager.getIntervalDuration())
            
            ZStack {
                // Background circle
                Circle()
                    .stroke(Theme.backgroundSecondary, lineWidth: 12)
                    .frame(width: 200, height: 200)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        manager.currentIntervalType == "Fast" ? Theme.error : Theme.primary,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.1), value: progress)
                
                // Time display
                VStack(spacing: Theme.Spacing.mini) {
                    Text(formatTime(timeToDisplay))
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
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

struct WorkoutControlsView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    
    var body: some View {
        HStack(spacing: Theme.Spacing.item) {
            Button(action: {
                if manager.isPaused {
                    manager.resumeWorkout()
                } else {
                    manager.pauseWorkout()
                }
            }) {
                Text(manager.isPaused ? "Resume" : "Pause")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.item)
                    .background(manager.isPaused ? Theme.primary : Theme.secondary)
                    .cornerRadius(16)
            }
            
            Button(action: {
                manager.stopWorkout()
            }) {
                Text("Stop")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.item)
                    .background(Theme.buttonDestructive)
                    .cornerRadius(16)
            }
        }
        .padding(.horizontal, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.section)
    }
}

struct NotStartedTimerView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Theme.backgroundSecondary, lineWidth: 12)
                .frame(width: 200, height: 200)
            
            // Time display
            VStack(spacing: Theme.Spacing.mini) {
                Text(formatTime(manager.getIntervalDuration()))
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.textPrimary)
                
                Text("ready")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let time = max(0, time)
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct LargeWorkoutButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.item)
            .background(Theme.buttonPrimary)
            .cornerRadius(16)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
            .shadow(color: Theme.buttonPrimary.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    WorkoutView()
        .environmentObject(WorkoutSessionManager.shared)
}
