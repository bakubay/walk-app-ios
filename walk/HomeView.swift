//
//  HomeView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject private var manager: WorkoutSessionManager
    @Environment(\.modelContext) private var modelContext
    
    @State private var showWorkoutView = false
    @State private var showOnboarding = false
    @State private var completedWorkout: WorkoutRecord?

    var body: some View {
        NavigationView {
            VStack(spacing: Theme.Spacing.section) {
                Spacer()
                
                VStack(spacing: Theme.Spacing.item) {
                    Image(systemName: "figure.walk.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Theme.sapphireBlue)
                    
                    Text("Ready to start your workout?")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)

                Button("Start Workout") {
                    manager.startWorkout()
                    showWorkoutView = true
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal)
                
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.Background.primary)
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showOnboarding = true
                    }) {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(Theme.accentGold)
                    }
                }
            }
            .fullScreenCover(isPresented: $showWorkoutView) {
                WorkoutView()
            }
            .sheet(isPresented: $showOnboarding) {
                OnboardingView()
            }
            .sheet(item: $completedWorkout) { workout in
                WorkoutSummaryView(workout: workout)
            }
            .onReceive(NotificationCenter.default.publisher(for: .workoutCompleted)) { notification in
                saveWorkout(notification: notification)
            }
            .onAppear(perform: checkActiveWorkout)
        }
    }

    private func checkActiveWorkout() {
        if manager.isWorkoutActive {
            showWorkoutView = true
        }
    }

    private func saveWorkout(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let totalIntervals = userInfo["totalIntervals"] as? Int,
              let intervalDuration = userInfo["intervalDuration"] as? TimeInterval,
              let date = userInfo["date"] as? Date else {
            return
        }
        
        let newRecord = WorkoutRecord(
            date: date,
            totalIntervals: totalIntervals,
            intervalDuration: intervalDuration
        )
        
        modelContext.insert(newRecord)
        print("✅ Workout record saved to database.")
        
        // Dismiss the workout view and show the summary
        showWorkoutView = false
        completedWorkout = newRecord
    }
}

// MARK: - Reusable Button Style
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Theme.Button.primary)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    HomeView()
        .environmentObject(WorkoutSessionManager.shared)
        .modelContainer(for: WorkoutRecord.self, inMemory: true)
}