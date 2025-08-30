//
//  StatsView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct StatsView: View {
    let workouts: [WorkoutRecord]

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            StatBox(title: "Current Streak", value: "\(currentStreak) Days")
            StatBox(title: "Longest Streak", value: "\(longestStreak) Days")
            StatBox(title: "Total Workouts", value: "\(workouts.count)")
        }
        .padding(.vertical, 10)
    }

    private var currentStreak: Int {
        guard !workouts.isEmpty else { return 0 }
        
        var streak = 0
        var currentDate = Calendar.current.startOfDay(for: Date())
        
        // Sort workouts by date descending to check from today backwards
        let sortedWorkouts = workouts.sorted { $0.date > $1.date }
        
        // Create a set of unique workout days
        let workoutDays = Set(sortedWorkouts.map { Calendar.current.startOfDay(for: $0.date) })
        
        // Check if today has a workout
        if workoutDays.contains(currentDate) {
            streak += 1
            currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
        } else {
            // If no workout today, check if yesterday had one. If not, streak is 0.
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
            if !workoutDays.contains(yesterday) {
                return 0
            }
        }
        
        // Continue checking for previous consecutive days
        while workoutDays.contains(currentDate) {
            streak += 1
            currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
        }
        
        return streak
    }

    private var longestStreak: Int {
        guard !workouts.isEmpty else { return 0 }
        
        let sortedWorkouts = workouts.sorted { $0.date < $1.date }
        let uniqueDays = Set(sortedWorkouts.map { Calendar.current.startOfDay(for: $0.date) })
        
        var maxStreak = 0
        
        for day in uniqueDays {
            var currentStreak = 1
            var nextDay = Calendar.current.date(byAdding: .day, value: 1, to: day)!
            while uniqueDays.contains(nextDay) {
                currentStreak += 1
                nextDay = Calendar.current.date(byAdding: .day, value: 1, to: nextDay)!
            }
            if currentStreak > maxStreak {
                maxStreak = currentStreak
            }
        }
        
        return maxStreak
    }
}

struct StatBox: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    // Example data for preview
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WorkoutRecord.self, configurations: config)
    
    // Create sample data to pass to the view
    let record1 = WorkoutRecord(date: Date().addingTimeInterval(-86400 * 2), totalIntervals: 5, intervalDuration: 180) // 2 days ago
    let record2 = WorkoutRecord(date: Date().addingTimeInterval(-86400), totalIntervals: 5, intervalDuration: 180) // yesterday
    let record3 = WorkoutRecord(date: Date(), totalIntervals: 5, intervalDuration: 180) // today

    // The view expects an array, so we pass it directly.
    StatsView(workouts: [record1, record2, record3])
        .modelContainer(container) // Provide a container for the preview environment
}
