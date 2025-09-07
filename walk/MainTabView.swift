//
//  MainTabView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext


    var body: some View {
        TabView {
            WorkoutView()
                .environmentObject(WorkoutSessionManager.shared)
                .environmentObject(MuteManager.shared)
                .tabItem {
                    Label("Workout", systemImage: "figure.walk")
                }

            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.xaxis")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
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

        let newRecord = WorkoutRecord(date: date, totalIntervals: totalIntervals, intervalDuration: intervalDuration)
        modelContext.insert(newRecord)
    }
}


#Preview {
    MainTabView()
        .environmentObject(WorkoutSessionManager.shared)
        .environmentObject(MuteManager.shared)
}
