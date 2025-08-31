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
        VStack(spacing: Theme.Spacing.item) {
            StatBox(
                title: "Current Streak",
                value: "\(currentStreak) Days",
                icon: "flame.fill",
                color: Theme.accentGold
            )
            StatBox(
                title: "Longest Streak",
                value: "\(longestStreak) Days",
                icon: "crown.fill",
                color: Theme.sapphireBlue
            )
            StatBox(
                title: "Total Workouts",
                value: "\(workouts.count)",
                icon: "figure.walk",
                color: Theme.accentRed
            )
        }
        .padding(.vertical, Theme.Padding.vertical)
    }

    private var currentStreak: Int {
        guard !workouts.isEmpty else { return 0 }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let workoutDays = Set(workouts.map { calendar.startOfDay(for: $0.date) })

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
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.compact) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.mini) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(color.opacity(0.8))
                    .textCase(.uppercase)
                    .tracking(1.0)
                    .fontWeight(.medium)
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primaryText)
            }
            Spacer()
        }
        .padding(Theme.Spacing.compact)
        .background(Theme.Background.secondary)
        .cornerRadius(Theme.Spacing.tight)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Spacing.tight)
                .stroke(Theme.Background.tertiary, lineWidth: 1)
        )
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WorkoutRecord.self, configurations: config)
    
    let record1 = WorkoutRecord(date: Date().addingTimeInterval(-86400 * 2), totalIntervals: 5, intervalDuration: 180)
    let record2 = WorkoutRecord(date: Date().addingTimeInterval(-86400), totalIntervals: 5, intervalDuration: 180)
    let record3 = WorkoutRecord(date: Date(), totalIntervals: 5, intervalDuration: 180)

    return StatsView(workouts: [record1, record2, record3])
        .modelContainer(container)
        .padding()
        .background(Theme.Background.primary)
}
