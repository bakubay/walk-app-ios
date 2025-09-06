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
    @State private var selectedTab: Int = 0
    @State private var selectedDate: Date? = nil

    private var workoutDates: Set<DateComponents> {
        let calendar = Calendar.current
        let dates = Set(allWorkouts.map {
            let startOfDay = calendar.startOfDay(for: $0.date)
            return calendar.dateComponents([.year, .month, .day], from: startOfDay)
        })

        return dates
    }

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                Text("Your Progress")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal, Theme.Padding.horizontal)
                    .padding(.top, Theme.Padding.vertical)
                    .padding(.bottom, Theme.Spacing.group)
                
                // Tab switcher
                Picker("View", selection: $selectedTab) {
                    Text("Stats").tag(0)
                    Text("Workouts").tag(1)
                    Text("Calendar").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, Theme.Padding.horizontal)
                .padding(.bottom, Theme.Spacing.group)
                
                // Content area
                ScrollView {
                    VStack {
                        if selectedTab == 0 {
                            statsView
                        } else if selectedTab == 1 {
                            historyView
                        } else {
                            calendarView
                        }
                    }
                    .padding(.top, Theme.Spacing.compact)
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Tab Views
    
    @ViewBuilder
    private var statsView: some View {
        StatsView(workouts: allWorkouts)
            .padding(.horizontal, Theme.Padding.horizontal)
    }
    
    @ViewBuilder
    private var historyView: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.group) {
            if allWorkouts.isEmpty {
                emptyStateView
                    .padding(.horizontal, Theme.Padding.horizontal)
            } else {
                LazyVStack(spacing: Theme.Spacing.item) {
                    ForEach(allWorkouts) { workout in
                        workoutCard(for: workout)
                    }
                }
                .padding(.horizontal, Theme.Padding.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var calendarView: some View {
        VStack(spacing: Theme.Spacing.group) {
            CustomCalendarView(selectedDate: $selectedDate, workoutDates: workoutDates)
                .id(workoutDates)
                .background(Theme.backgroundSecondary)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            
            // Selected date workouts section
            if let selectedDate = selectedDate {
                selectedDateWorkoutsView(for: selectedDate)
            }
        }
        .padding(.horizontal, Theme.Padding.horizontal)
    }
    
    // MARK: - Helper Views
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: Theme.Spacing.element) {
            Image(systemName: "figure.walk.circle")
                .font(.system(size: 60))
                .foregroundColor(Theme.secondary)

            VStack(spacing: Theme.Spacing.compact) {
                Text("No Workouts Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Complete a workout to see your progress here.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.group)
            }
        }
        .padding(.vertical, Theme.Spacing.section)
        .frame(maxWidth: .infinity)
        .background(Theme.backgroundSecondary)
        .cornerRadius(16)
    }
    
    @ViewBuilder
    private func workoutCard(for workout: WorkoutRecord) -> some View {
        VStack(spacing: Theme.Spacing.group) {
            HStack {
                HStack(spacing: Theme.Spacing.tight) {
                    Image(systemName: "calendar")
                        .foregroundColor(Theme.primary)
                    Text(workout.date, style: .date)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                Spacer()
                Text(workout.date, style: .time)
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
            }

            HStack(spacing: Theme.Spacing.section) {
                statItem(title: "Intervals", value: "\(workout.totalIntervals)", color: Theme.primary)
                statItem(title: "Duration", value: formatTime(workout.totalDuration), color: Theme.secondary)
            }
        }
        .padding(Theme.Padding.horizontal)
        .padding(.vertical, Theme.Padding.vertical)
        .background(Theme.backgroundSecondary)
        .cornerRadius(16)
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
    
    @ViewBuilder
    private func selectedDateWorkoutsView(for date: Date) -> some View {
        let dayWorkouts = workoutsForDate(date)
        
        VStack(alignment: .leading, spacing: Theme.Spacing.group) {
            HStack {
                Text("Workouts for \(date, style: .date)")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(dayWorkouts.count) workout\(dayWorkouts.count == 1 ? "" : "s")")
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
            }
            
            if dayWorkouts.isEmpty {
                VStack(spacing: Theme.Spacing.compact) {
                    Image(systemName: "figure.walk.circle")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.secondary.opacity(0.6))
                    Text("No workouts on this day")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.section)
                .background(Theme.backgroundSecondary.opacity(0.5))
                .cornerRadius(12)
            } else {
                LazyVStack(spacing: Theme.Spacing.item) {
                    ForEach(dayWorkouts) { workout in
                        workoutCard(for: workout)
                    }
                }
            }
        }
        .padding(Theme.Padding.horizontal)
        .padding(.vertical, Theme.Padding.vertical)
        .background(Theme.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
    
    // MARK: - Helper Functions
    
    private func workoutsForDate(_ date: Date) -> [WorkoutRecord] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return allWorkouts.filter { workout in
            workout.date >= startOfDay && workout.date < endOfDay
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let time = max(0, time)
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WorkoutRecord.self, configurations: config)

    // Add more sample data for the preview to show highlighting
    let today = Date()
    let calendar = Calendar.current
    let records = [
        WorkoutRecord(date: today, totalIntervals: 10, intervalDuration: 180),
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -1, to: today)!, totalIntervals: 8, intervalDuration: 120),
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -2, to: today)!, totalIntervals: 5, intervalDuration: 180),
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -3, to: today)!, totalIntervals: 6, intervalDuration: 200), // 4th day
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -4, to: today)!, totalIntervals: 9, intervalDuration: 160), // 5th day
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -5, to: today)!, totalIntervals: 12, intervalDuration: 150), // 6th day
        WorkoutRecord(date: calendar.date(byAdding: .day, value: -6, to: today)!, totalIntervals: 7, intervalDuration: 240)
    ]
    
    for record in records {
        container.mainContext.insert(record)
    }

    return ProgressView()
        .modelContainer(container)
}
