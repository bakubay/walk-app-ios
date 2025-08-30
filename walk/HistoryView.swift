//
//  HistoryView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @Query(sort: \WorkoutRecord.date, order: .reverse) private var workouts: [WorkoutRecord]

    var body: some View {
        NavigationView {
            List {
                ForEach(workouts) { workout in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(workout.date, style: .date)
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Intervals")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(workout.totalIntervals)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .leading) {
                                Text("Duration")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(formatTime(workout.totalDuration))
                                    .font(.title2)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Workout History")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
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

#Preview {
    HistoryView()
        .modelContainer(for: WorkoutRecord.self, inMemory: true)
}
