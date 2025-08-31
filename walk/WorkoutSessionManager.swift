//
//  WorkoutSessionManager.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import ActivityKit
import AVFAudio
import AudioToolbox
import UIKit





// Note: Ensure that `walk_liveAttributes` is available in this target,
// typically by importing your widget extension module.
// e.g., import walk_live

extension Notification.Name {
    static let workoutCompleted = Notification.Name("workoutCompleted")
}

final class WorkoutSessionManager: ObservableObject {
    private enum Constants {
        static let defaultIntervalDuration: TimeInterval = 180
        static let defaultTotalIntervals: Int = 10
    }

    // MARK: - UserDefaults Keys
    private enum UserDefaultsKeys {
        static let workoutState = "workoutState"
        static let intervalDuration = "intervalDuration"
        static let totalIntervals = "totalIntervals"
    }

    // Struct to hold the saved state in a codable format
    struct SavedWorkoutState: Codable {
        var isWorkoutActive: Bool
        var isPaused: Bool
        var timeRemaining: TimeInterval
        var currentInterval: Int
        var intervalDuration: TimeInterval
        var totalIntervals: Int
        var intervalEndDate: Date?
    }
    
    // Singleton instance
    static let shared = WorkoutSessionManager()

    // Published properties for UI updates
    @Published var isWorkoutActive: Bool = false
    @Published var isPaused: Bool = false
    @Published var timeRemaining: TimeInterval = 180
    @Published var currentInterval: Int = 0

    // Private properties for internal logic
    private var timer: Timer?
    private var liveActivity: Activity<walk_liveAttributes>? = nil
    private var intervalDuration: TimeInterval = 180 // Default to 3 minutes
    private var totalIntervals: Int = 10
    @Published private(set) var intervalEndDate: Date?

    private var silentAudioPlayer: AVAudioPlayer?
    private var isAudioSessionConfigured = false

    private init() {
        prepareSilentAudioPlayer()
        cleanupExistingActivities()
        
        loadSettings() // Load saved settings first
        restoreState() // Then restore any active workout state
        
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
    }
    
    // MARK: - Settings Management

    private func loadSettings() {
        let savedDuration = UserDefaults.standard.double(forKey: UserDefaultsKeys.intervalDuration)
        let savedIntervals = UserDefaults.standard.integer(forKey: UserDefaultsKeys.totalIntervals)

        // Use saved values or defaults
        self.intervalDuration = savedDuration > 0 ? savedDuration : Constants.defaultIntervalDuration
        self.totalIntervals = savedIntervals > 0 ? savedIntervals : Constants.defaultTotalIntervals
        
        // If no workout is active, the time remaining should reflect the current interval duration setting
        if !isWorkoutActive {
            self.timeRemaining = self.intervalDuration
        }
        
        print("⚙️ Settings loaded: \(intervalDuration)s duration, \(totalIntervals) intervals.")
    }

    func updateWorkoutSettings(duration: TimeInterval, intervals: Int) {
        self.intervalDuration = duration
        self.totalIntervals = intervals

        // Save to UserDefaults
        UserDefaults.standard.set(duration, forKey: UserDefaultsKeys.intervalDuration)
        UserDefaults.standard.set(intervals, forKey: UserDefaultsKeys.totalIntervals)
        
        // If a workout is not currently active, update the displayed time
        if !isWorkoutActive {
            self.timeRemaining = duration
        }
        
        print("⚙️ Settings updated and saved.")
    }
    
    // Public getters for SettingsView
    func getIntervalDuration() -> TimeInterval {
        return intervalDuration
    }
    
    func getTotalIntervals() -> Int {
        return totalIntervals
    }

    var currentIntervalType: String {
        if currentInterval % 2 == 1 {
            return "Fast"
        } else {
            return "Slow"
        }
    }

    // MARK: - State Restoration
    
    private func saveState() {
        let state = SavedWorkoutState(
            isWorkoutActive: isWorkoutActive,
            isPaused: isPaused,
            timeRemaining: timeRemaining,
            currentInterval: currentInterval,
            intervalDuration: intervalDuration,
            totalIntervals: totalIntervals,
            intervalEndDate: intervalEndDate
        )
        
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.workoutState)
            print("💾 Workout state saved.")
        }
    }
    
    private func restoreState() {
        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.workoutState),
              let state = try? JSONDecoder().decode(SavedWorkoutState.self, from: data) else {
            print("No saved workout state found.")
            return
        }
        
        print("🔄 Restoring workout state...")
        
        // Restore properties
        self.isWorkoutActive = state.isWorkoutActive
        self.isPaused = state.isPaused
        self.timeRemaining = state.timeRemaining
        self.currentInterval = state.currentInterval
        self.intervalDuration = state.intervalDuration
        self.totalIntervals = state.totalIntervals
        self.intervalEndDate = state.intervalEndDate
        
        // If the app was terminated mid-workout, we need to resume the logic
        if isWorkoutActive {
            if !isPaused {
                // The workout was running. We need to sync time and restart the timer.
                syncTimerWithActualTime()
                silentAudioPlayer?.play()
                startTimer()
                // It's also a good idea to restart the Live Activity
                forceRestartLiveActivity()
            } else {
                // The workout was paused. We just need to show the correct UI.
                // No timer or audio needed until user resumes.
            }
        }
    }
    
    private func clearState() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.workoutState)
        print("🗑️ Cleared saved workout state.")
    }
    
    @objc private func appDidEnterBackground() {
        if isWorkoutActive && !isPaused {
            // Keep the intervalEndDate so we can resume properly
            // Don't stop the timer - let it continue in background
            print("📱 App backgrounded during active workout - timer continues")
        } else if !isWorkoutActive {
            // If no workout is active, we can clean up any existing activities.
            cleanupExistingActivities()
        }
        // Note: Timer continues running in background for workout apps
    }
    
    @objc private func appWillEnterForeground() {
        if isWorkoutActive && !isPaused {
            // Sync the timer with actual time elapsed
            syncTimerWithActualTime()
            print("📱 App foregrounded - syncing timer")
        }
    }

    // MARK: - Background Sync
    
    private func syncTimerWithActualTime() {
        guard var endDate = intervalEndDate else { return }
        
        var timeFromEndDate = endDate.timeIntervalSinceNow
        
        // Loop until the timer is in a valid (future) state
        while timeFromEndDate <= 0 {
            // An interval has completed
            playChime()
            currentInterval += 1

            if currentInterval > totalIntervals {
                finishWorkout()
                return // Workout is over
            }
            
            // Move to the next interval's end date
            endDate = endDate.addingTimeInterval(intervalDuration)
            self.intervalEndDate = endDate // Update the stored end date
            timeFromEndDate = endDate.timeIntervalSinceNow
        }
        
        // Now that we've processed all missed intervals, set the final timeRemaining
        self.timeRemaining = timeFromEndDate
        updateLiveActivityImmediate()
        print("📱 App foregrounded - synced timer. New interval: \(currentInterval), Time remaining: \(timeRemaining)")
    }

    // MARK: - Audio Management

    private func prepareSilentAudioPlayer() {
        guard let silentAudioURL = createSilentWaveFile() else {
            print("Could not create silent audio file.")
            return
        }
        
        do {
            silentAudioPlayer = try AVAudioPlayer(contentsOf: silentAudioURL)
            silentAudioPlayer?.numberOfLoops = -1 // Loop indefinitely
            silentAudioPlayer?.prepareToPlay()
        } catch {
            print("Failed to initialize silent audio player: \(error)")
        }
    }

    private func createSilentWaveFile() -> URL? {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let fileURL = cacheDir.appendingPathComponent("silence.wav")

        // If file already exists, no need to recreate it
        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL
        }

        // A valid, Base64-encoded silent WAV file.
        let base64Sound = "UklGRk9vT19XQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YU9vT19AAAAAAAAAAA=="
        guard let audioData = Data(base64Encoded: base64Sound) else {
            print("Could not decode base64 sound.")
            return nil
        }

        do {
            try audioData.write(to: fileURL)
            return fileURL
        } catch {
            print("Could not write silent wave file: \(error)")
            return nil
        }
    }

    private func setupAudioSession() {
    do {
        let audioSession = AVAudioSession.sharedInstance()
        #if targetEnvironment(simulator)
        try audioSession.setCategory(.playback)
        #else
        // This should now work because we're calling it at a safer time.
        try audioSession.setCategory(.playback, options: AVAudioSession.CategoryOptions([.mixWithOthers]))
        #endif
        print("✅ Audio session category configured successfully.")
    } catch {
        print("❌ Failed to configure audio session category: \(error)")
    }
}

    private func cleanupExistingActivities() {
        Task {
            // End all existing activities for this app
            for activity in Activity<walk_liveAttributes>.activities {
                await activity.end(ActivityContent(state: walk_liveAttributes.ContentState(
                    emoji: "🛑",
                    timeRemaining: 0,
                    currentInterval: 0,
                    totalIntervals: 0,
                    isPaused: false,
                    endDate: Date()
                ), staleDate: nil), dismissalPolicy: .immediate)
                print("Cleaned up existing activity: \(activity.id)")
            }
        }
    }

    private func playChime() {
        // Play system sound 1005 (Mail Sent) - a pleasant notification sound
        AudioServicesPlayAlertSound(1005)
    }

    // MARK: - Public Control Methods

    func startWorkout() {
    // --- NEW SETUP LOGIC ---
    // Configure the audio session only once, right before it's needed.
    if !isAudioSessionConfigured {
        setupAudioSession()
        isAudioSessionConfigured = true
    }
    
    // Activate the session every time a workout starts
    do {
        try AVAudioSession.sharedInstance().setActive(true)
        print("🎤 Audio Session Activated")
    } catch {
        print("❌ Failed to activate audio session: \(error)")
    }
    // --- END NEW LOGIC ---

    isWorkoutActive = true
    isPaused = false
    currentInterval = 1
    timeRemaining = intervalDuration
    intervalEndDate = Date().addingTimeInterval(timeRemaining)

    silentAudioPlayer?.play()
    startLiveActivity()
    startTimer()
    saveState()
}

    func pauseWorkout() {
        timer?.invalidate()
        timer = nil
        isPaused = true
        silentAudioPlayer?.pause()
        
        // Capture the remaining time from the last valid end date.
        if let endDate = intervalEndDate {
            timeRemaining = max(0, endDate.timeIntervalSinceNow)
        }
        
        // Invalidate the end date. A new one will be created on resume.
        intervalEndDate = nil
        
        updateLiveActivityImmediate()
        saveState()
    }

    func resumeWorkout() {
        isPaused = false
        // Create a new end date based on the time that was remaining.
        intervalEndDate = Date().addingTimeInterval(timeRemaining)
        silentAudioPlayer?.play()
        startTimer()
        updateLiveActivityImmediate()
        saveState()
    }

    func stopWorkout() {
        endLiveActivity()

        timer?.invalidate()
        timer = nil
        intervalEndDate = nil
        silentAudioPlayer?.stop()

        // Reset all state
        isWorkoutActive = false
        isPaused = false
        currentInterval = 0
        timeRemaining = intervalDuration
        
        clearState()

        // Deactivate audio session
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
    }
    
    private func finishWorkout() {
        // Post notification with workout data
        let workoutData: [String: Any] = [
            "totalIntervals": totalIntervals,
            "intervalDuration": intervalDuration,
            "date": Date()
        ]
        NotificationCenter.default.post(name: .workoutCompleted, object: nil, userInfo: workoutData)
        
        // Use the existing stop logic to clean up
        stopWorkout()
    }

    // MARK: - Internal Timer Logic

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateTimer()
        }
        // Ensure timer continues in background
        if let timer = timer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }

    private func updateTimer() {
        guard let endDate = intervalEndDate else {
            stopWorkout()
            return
        }

        timeRemaining = max(0, endDate.timeIntervalSinceNow)

        if timeRemaining <= 0 {
            // Interval completed
            playChime()

            currentInterval += 1

            // Check if workout is finished
            if currentInterval > totalIntervals {
                finishWorkout()
            } else {
                // Start next interval
                timeRemaining = intervalDuration
                intervalEndDate = Date().addingTimeInterval(timeRemaining)
                // Update live activity for new interval
                updateLiveActivityImmediate()
                saveState()
            }
        }
    }

    func setIntervalDuration(_ duration: TimeInterval) {
        // This function is now primarily for debugging/testing.
        // Permanent changes should go through updateWorkoutSettings.
        self.intervalDuration = duration
        if !isWorkoutActive {
            timeRemaining = duration
        }
    }

    // MARK: - Live Activity Management

    func checkLiveActivityStatus() {
        print("🔍 Live Activity Status Check:")
        print("   - Current activity exists: \(liveActivity != nil)")
        print("   - Activity ID: \(liveActivity?.id ?? "None")")
        print("   - Total activities: \(Activity<walk_liveAttributes>.activities.count)")
        print("   - Workout active: \(isWorkoutActive)")
        print("   - Time remaining: \(timeRemaining)")
        print("   - Current interval: \(currentInterval)/\(totalIntervals)")
        print("   - Is paused: \(isPaused)")
    }

    func forceRestartLiveActivity() {
        print("🔄 Force restarting live activity...")
        endLiveActivity()

        // Wait a bit for cleanup, then restart
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if self.isWorkoutActive {
                self.startLiveActivity()
            }
        }
    }

    private func startLiveActivity() {
        print("🚀 Attempting to start live activity...")
        print("📱 Are Live Activities enabled: \(ActivityAuthorizationInfo().areActivitiesEnabled)")
        print("🏃 Workout active: \(isWorkoutActive), Paused: \(isPaused)")

        // Ensure Live Activities are enabled.
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("❌ Live Activities are not enabled. Please enable them in Settings > Developer (if developer mode) or check system capabilities.")
            return
        }

        // Define the static attributes.
        let attributes = walk_liveAttributes(name: "Interval Walking", intervalDuration: intervalDuration)

        // Define the initial dynamic state.
        let endDate = intervalEndDate ?? Date().addingTimeInterval(timeRemaining)
        let initialState = walk_liveAttributes.ContentState(
            emoji: isPaused ? "⏸️" : "🏃‍♂️",
            timeRemaining: timeRemaining,
            currentInterval: currentInterval,
            totalIntervals: totalIntervals,
            isPaused: isPaused,
            endDate: endDate
        )

        // Try to start the activity.
        do {
            liveActivity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: nil),
                pushType: nil // Use nil for local-only updates
            )
            print("Live Activity started successfully with ID: \(liveActivity?.id ?? "N/A")")
        } catch {
            print("Error starting Live Activity: \(error.localizedDescription)")
            print("This might be due to: 1) No Live Activities entitlement, 2) Widget extension not built, 3) System restrictions, or 4) Existing activity conflicts")
            print("Error type: \(type(of: error))")
        }
    }

    private func updateLiveActivityImmediate() {
        // An update requires a running activity.
        guard let activity = liveActivity else {
            print("⚠️ No live activity found to update")
            return
        }
        print("🔄 Updating live activity...")

        // Create the new state with proper end date for timer
        let endDate = intervalEndDate ?? Date().addingTimeInterval(timeRemaining)
        let updatedState = walk_liveAttributes.ContentState(
            emoji: isPaused ? "⏸️" : "🏃‍♂️",
            timeRemaining: timeRemaining,
            currentInterval: currentInterval,
            totalIntervals: totalIntervals,
            isPaused: isPaused,
            endDate: endDate
        )

        // Update the activity with high priority to minimize timing delays
        // Set stale date to a few seconds from now to prevent fallback to relative time
        let staleDate = Date().addingTimeInterval(30) // 30 seconds from now
        Task(priority: .high) {
            await activity.update(ActivityContent(state: updatedState, staleDate: staleDate))
        }
    }

    private func endLiveActivity() {
        Task {
            // End the activity with a final state and dismiss it immediately.
            await liveActivity?.end(ActivityContent(state: walk_liveAttributes.ContentState(
                emoji: "✅",
                timeRemaining: 0,
                currentInterval: totalIntervals,
                totalIntervals: totalIntervals,
                isPaused: false,
                endDate: Date()
            ), staleDate: nil), dismissalPolicy: .immediate)
            liveActivity = nil // Clear the reference
            print("Live Activity ended.")
        }
    }
}
