//
//  SettingsViewModel.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import Foundation
import Combine

class SettingsViewModel: ObservableObject {
    @Published var intervalDurationMinutes: Double
    @Published var totalIntervals: Int

    private let manager: WorkoutSessionManager
    private var cancellables = Set<AnyCancellable>()

    init(manager: WorkoutSessionManager) {
        self.manager = manager
        self.intervalDurationMinutes = manager.getIntervalDuration() / 60
        self.totalIntervals = manager.getTotalIntervals()

        // Observe the manager for changes
        manager.$timeRemaining
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateFromManager()
            }
            .store(in: &cancellables)
    }

    private func updateFromManager() {
        // Only update if there's no active workout, to avoid overwriting user's unsaved changes
        if !manager.isWorkoutActive {
            self.intervalDurationMinutes = manager.getIntervalDuration() / 60
            self.totalIntervals = manager.getTotalIntervals()
        }
    }

    func save() {
        let durationInSeconds = intervalDurationMinutes * 60
        manager.updateWorkoutSettings(duration: durationInSeconds, intervals: totalIntervals)
    }
}
