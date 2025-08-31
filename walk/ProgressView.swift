//
//  ProgressView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct ProgressView: View {
    @Query(sort: \WorkoutRecord.date, order: .reverse) private var allWorkouts: [WorkoutRecord]
    @State private var selectedDate: Date? = nil

    private var workoutDates: Set<DateComponents> {
        Set(allWorkouts.map { Calendar.current.dateComponents([.year, .month, .day], from: $0.date) })
    }

    private var filteredWorkouts: [WorkoutRecord] {
        guard let selectedDate = selectedDate else {
            return []
        }
        return allWorkouts.filter { workout in
            Calendar.current.isDate(workout.date, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.section) {
                    // Calendar section
                    VStack(spacing: Theme.Spacing.group) {
                        HStack {
                            Text("Workout Calendar")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Spacer()
                            if !workoutDates.isEmpty {
                                Text("\(workoutDates.count) workout days")
                                    .font(.caption)
                                    .foregroundColor(Theme.champagneGold.opacity(0.8))
                                    .padding(.horizontal, Theme.Spacing.compact)
                                    .padding(.vertical, Theme.Spacing.mini)
                                    .background(Theme.Background.tertiary)
                                    .cornerRadius(Theme.Spacing.tight)
                            }
                        }
                        .padding(.horizontal, Theme.Padding.horizontal)

                        CustomCalendarView(selectedDate: $selectedDate, workoutDates: workoutDates)
                            .frame(height: 350)
                            .padding(.horizontal, Theme.Padding.horizontal)
                    }
                    .padding(.top, Theme.Spacing.compact)

                    // Workout details section
                    if let date = selectedDate {
                        workoutDetailsSection(for: date)
                    } else {
                        emptyStateView
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.Background.primary)
            .navigationTitle("Progress")
        }
    }
    
    // MARK: - Helper Views
    
    @ViewBuilder
    private func workoutDetailsSection(for date: Date) -> some View {
        VStack(spacing: Theme.Spacing.element) {
            HStack {
                Text("Workouts on \(date, style: .date)")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal, Theme.Padding.horizontal)

            if filteredWorkouts.isEmpty {
                noWorkoutsView(for: date)
            } else {
                LazyVStack(spacing: Theme.Spacing.item) {
                    ForEach(filteredWorkouts) { workout in
                        workoutCard(for: workout)
                    }
                }
                .padding(.horizontal, Theme.Padding.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: Theme.Spacing.element) {
            Image(systemName: "calendar.circle")
                .font(.system(size: 60))
                .foregroundColor(Theme.champagneGold)

            VStack(spacing: Theme.Spacing.compact) {
                Text("Select a Date")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Tap on a date to view your workout history.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.group)
            }
        }
        .padding(.vertical, Theme.Spacing.section)
        .padding(.horizontal, Theme.Padding.horizontal)
    }
    
    @ViewBuilder
    private func noWorkoutsView(for date: Date) -> some View {
        VStack(spacing: Theme.Spacing.group) {
            Image(systemName: "figure.walk.circle")
                .font(.system(size: 48))
                .foregroundColor(Theme.champagneGold.opacity(0.6))

            VStack(spacing: Theme.Spacing.tight) {
                Text("No workouts recorded")
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("You didn't have any workouts on this day.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(Theme.Spacing.section)
        .background(Theme.Background.secondary)
        .cornerRadius(Theme.Spacing.group)
        .padding(.horizontal, Theme.Padding.horizontal)
    }
    
    @ViewBuilder
    private func workoutCard(for workout: WorkoutRecord) -> some View {
        VStack(spacing: Theme.Spacing.group) {
            HStack {
                HStack(spacing: Theme.Spacing.tight) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(Theme.sapphireBlue)
                    Text("\(workout.date, style: .time)")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                Spacer()
                Image(systemName: "figure.walk")
                    .foregroundColor(Theme.champagneGold)
            }

            HStack(spacing: Theme.Spacing.section) {
                statItem(title: "Intervals", value: "\(workout.totalIntervals)", color: Theme.sapphireBlue)
                statItem(title: "Duration", value: formatTime(workout.totalDuration), color: Theme.champagneGold)
            }
        }
        .padding(Theme.Padding.vertical)
        .background(Theme.Background.secondary)
        .cornerRadius(Theme.Spacing.group)
    }
    
    @ViewBuilder
    private func statItem(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mini) {
            Text(title)
                .font(.caption)
                .foregroundColor(color.opacity(0.8))
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Helper Functions
    
    private func formatTime(_ time: TimeInterval) -> String {
        let time = max(0, time)
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    ProgressView()
        .modelContainer(for: WorkoutRecord.self, inMemory: true)
}
