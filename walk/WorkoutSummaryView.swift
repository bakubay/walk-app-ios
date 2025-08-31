//
//  WorkoutSummaryView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI

struct WorkoutSummaryView: View {
    @Environment(\.dismiss) var dismiss
    let workout: WorkoutRecord

    var body: some View {
        VStack(spacing: 20) {
            Text("Workout Complete!")
                .font(.largeTitle)
                .fontWeight(.bold)

            VStack(alignment: .leading, spacing: 15) {
                SummaryDetailRow(label: "Date", value: workout.date.formatted(date: .abbreviated, time: .shortened))
                SummaryDetailRow(label: "Total Intervals", value: "\(workout.totalIntervals)")
                SummaryDetailRow(label: "Interval Duration", value: formatTime(workout.intervalDuration))
                SummaryDetailRow(label: "Total Duration", value: formatTime(workout.totalDuration), isTotal: true)
            }
            .padding()
            .background(Theme.Background.secondary)
            .cornerRadius(12)

            Spacer()

            Button(action: {
                dismiss()
            }) {
                Text("Done")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.Button.primary)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d min %02d sec", minutes, seconds)
    }
}

struct SummaryDetailRow: View {
    let label: String
    let value: String
    var isTotal: Bool = false

    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Text(label)
                    .foregroundColor(Theme.champagneGold)
                Spacer()
                Text(value)
                    .fontWeight(isTotal ? .bold : .regular)
                    .foregroundColor(Theme.primaryText)
            }
            if !isTotal {
                Divider()
            }
        }
        .font(.body)
    }
}

#Preview {
    WorkoutSummaryView(workout: WorkoutRecord(
        date: Date(),
        totalIntervals: 10,
        intervalDuration: 180
    ))
}
