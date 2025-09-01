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

// MARK: - Live Activity Support
// Note: walk_liveAttributes is defined in the widget extension target.
// Make sure both targets have access to this shared type.
// If you get compilation errors, ensure the widget extension target
// is properly configured to share this type with the main app.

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
        static let intervalDuration = "intervalDuration"
        static let totalIntervals = "totalIntervals"
    }
    
    // Singleton instance
    static let shared = WorkoutSessionManager()

    // Published properties for UI updates
    @Published var isWorkoutActive: Bool = false
    @Published var isPaused: Bool = false
    @Published var timeRemaining: TimeInterval = 180
    @Published var currentInterval: Int = 0

    // Private properties for internal logic
    private var dispatchTimer: DispatchSourceTimer?
    private let timerQueue = DispatchQueue(label: "com.walk.timerQueue", qos: .userInitiated)
    private var liveActivity: Activity<walk_liveAttributes>? = nil
    private var intervalDuration: TimeInterval = 180 // Default to 3 minutes
    private var totalIntervals: Int = 10
    @Published private(set) var intervalEndDate: Date?

    private var workoutStartDate: Date?
    private var pauseDate: Date?
    private var totalPausedTime: TimeInterval = 0

    private var silentAudioPlayer: AVAudioPlayer?
    private var isAudioSessionConfigured = false

    private init() {
        prepareSilentAudioPlayer()
        cleanupExistingActivities()

        loadSettings() // Load saved settings

        // App lifecycle notifications
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)

        // Audio session interruption notifications
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioSessionInterruption), name: AVAudioSession.interruptionNotification, object: nil)
    }
    
    // MARK: - Audio Interruption Handling
    
    @objc private func handleAudioSessionInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }

        switch type {
        case .began:
            print("🎤 Audio session interruption began.")
            if isWorkoutActive && !isPaused {
                pauseWorkout()
            }
            
        case .ended:
            print("🎤 Audio session interruption ended.")
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) {
                print("🎤 System suggests we should resume audio.")
                if isWorkoutActive && isPaused {
                    do {
                        try AVAudioSession.sharedInstance().setActive(true)
                        print("🎤 Audio session re-activated after interruption.")
                    } catch {
                        print("❌ Failed to re-activate audio session after interruption: \(error.localizedDescription)")
                    }
                }
            }
        @unknown default:
            break
        }
    }
    
    // MARK: - Settings Management

    private func loadSettings() {
        let savedDuration = UserDefaults.standard.double(forKey: UserDefaultsKeys.intervalDuration)
        let savedIntervals = UserDefaults.standard.integer(forKey: UserDefaultsKeys.totalIntervals)

        self.intervalDuration = savedDuration > 0 ? savedDuration : Constants.defaultIntervalDuration
        self.totalIntervals = savedIntervals > 0 ? savedIntervals : Constants.defaultTotalIntervals
        
        if !isWorkoutActive {
            self.timeRemaining = self.intervalDuration
        }
        
        print("⚙️ Settings loaded: \(intervalDuration)s duration, \(totalIntervals) intervals.")
    }

    func updateWorkoutSettings(duration: TimeInterval, intervals: Int) {
        self.intervalDuration = duration
        self.totalIntervals = intervals

        UserDefaults.standard.set(duration, forKey: UserDefaultsKeys.intervalDuration)
        UserDefaults.standard.set(intervals, forKey: UserDefaultsKeys.totalIntervals)
        
        if !isWorkoutActive {
            self.timeRemaining = duration
        }
        
        print("⚙️ Settings updated and saved.")
    }
    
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


    
    @objc private func appDidEnterBackground() {
        if isWorkoutActive && !isPaused {
            print("📱 App backgrounded during active workout - timer continues")
        } else if !isWorkoutActive {
            cleanupExistingActivities()
        }
    }
    
    @objc private func appWillEnterForeground() {
        // No timer syncing needed - live activity handles timing automatically
        print("📱 App foregrounded")
    }



    // MARK: - Haptic Feedback

    private func playHapticFeedback() {
        print("📳 Playing haptic feedback.")
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    // MARK: - Audio Management

    private func prepareSilentAudioPlayer() {
        guard let silentAudioURL = createSilentWaveFile() else {
            print("Could not create silent audio file.")
            return
        }
        
        do {
            silentAudioPlayer = try AVAudioPlayer(contentsOf: silentAudioURL)
            silentAudioPlayer?.numberOfLoops = -1
            silentAudioPlayer?.prepareToPlay()
        } catch {
            print("Failed to initialize silent audio player: \(error)")
        }
    }

    private func createSilentWaveFile() -> URL? {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let fileURL = cacheDir.appendingPathComponent("silence.wav")

        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL
        }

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
            try audioSession.setCategory(.playback, options: .mixWithOthers)
            #endif
            print("✅ Audio session category configured successfully.")
        } catch {
            print("❌ Failed to configure audio session category: \(error.localizedDescription)")
        }
    }

    private func cleanupExistingActivities() {
        Task {
            for activity in Activity<walk_liveAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
                print("🧹 Cleaned up existing activity: \(activity.id)")
            }
        }
    }
        private func playChime() {
        // Play system sound 1005 (Mail Sent) - a pleasant notification sound
        AudioServicesPlayAlertSound(1005)
    }

    // MARK: - Public Control Methods

    func startWorkout() {
        if !isAudioSessionConfigured {
            setupAudioSession()
            isAudioSessionConfigured = true
        }
        
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            print("🎤 Audio Session Activated")
        } catch {
            print("❌ Failed to activate audio session: \(error.localizedDescription)")
            return
        }

        isWorkoutActive = true
        isPaused = false
        currentInterval = 1
        timeRemaining = intervalDuration
        workoutStartDate = Date()
        intervalEndDate = workoutStartDate!.addingTimeInterval(timeRemaining)
        totalPausedTime = 0
        pauseDate = nil

        if silentAudioPlayer?.play() ?? false {
            print("🎧 Silent audio is playing.")
        } else {
            print("⚠️ Silent audio failed to play.")
        }
        
        startLiveActivity()
        startTimer()
    }

    func pauseWorkout() {
        dispatchTimer?.cancel()
        dispatchTimer = nil

        isPaused = true
        pauseDate = Date()
        silentAudioPlayer?.pause()

        if let endDate = intervalEndDate {
            timeRemaining = max(0, endDate.timeIntervalSinceNow)
        }

                intervalEndDate = nil

        // Update live activity immediately with current pause state
        Task {
            await updateLiveActivityImmediate()
        }
    }

    func resumeWorkout() {
        // Calculate pause duration before clearing pauseDate
        let pauseDuration = pauseDate.map { Date().timeIntervalSince($0) } ?? 0

        isPaused = false
        totalPausedTime += pauseDuration
        pauseDate = nil

        intervalEndDate = Date().addingTimeInterval(timeRemaining)
        silentAudioPlayer?.play()
        startTimer()

        // Update live activity with the new total pause time
        Task {
            await updateLiveActivityImmediate()
        }
    }

    func stopWorkout() {
        endLiveActivity()

        dispatchTimer?.cancel()
        dispatchTimer = nil
        
        intervalEndDate = nil
        silentAudioPlayer?.stop()

        isWorkoutActive = false
        isPaused = false
        currentInterval = 0
        timeRemaining = intervalDuration

        // Deactivating the audio session is now handled by the app lifecycle events
        // to prevent race conditions and premature app suspension.
    }
    
    private func finishWorkout() {
        let workoutData: [String: Any] = [
            "totalIntervals": totalIntervals,
            "intervalDuration": intervalDuration,
            "date": Date()
        ]
        NotificationCenter.default.post(name: .workoutCompleted, object: nil, userInfo: workoutData)
        
        stopWorkout()
    }

    // MARK: - Internal Timer Logic

    private func startTimer() {
        dispatchTimer?.cancel()

        // Use moderate frequency timer (0.5s) for better precision without battery drain
        dispatchTimer = DispatchSource.makeTimerSource(queue: timerQueue)
        dispatchTimer?.schedule(deadline: .now() + 0.5, repeating: 0.5)

        dispatchTimer?.setEventHandler { [weak self] in
            DispatchQueue.main.async {
                self?.updateTimer()
            }
        }

        dispatchTimer?.resume()
    }

    private func updateTimer() {
        guard let endDate = intervalEndDate else {
            stopWorkout()
            return
        }

        // Use continuous timing like live activity for better precision
        let now = Date()
        timeRemaining = max(0, endDate.timeIntervalSince(now))

        if timeRemaining <= 0 {
            // Interval completed - optimize processing order for minimal delay
            currentInterval += 1

            if currentInterval > totalIntervals {
                // Async processing for completion
                Task {
                    playChime()
                    playHapticFeedback()
                }
                finishWorkout()
            } else {
                // Set timer values immediately for minimal delay
                timeRemaining = intervalDuration
                intervalEndDate = Date().addingTimeInterval(timeRemaining)

                // No live activity update needed - timerInterval auto-updates
                // Only update if workout duration changes significantly

                // Non-critical operations in background
                DispatchQueue.global(qos: .background).async {
                    self.playChime()
                    self.playHapticFeedback()
                }
            }
        } else {
            // No periodic updates needed - timerInterval auto-updates every second
            // Live activity only needs updates for state changes (pause/resume)
        }
    }

    func setIntervalDuration(_ duration: TimeInterval) {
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

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("❌ Live Activities are not enabled.")
            return
        }

        let attributes = walk_liveAttributes(name: "Interval Walking", intervalDuration: intervalDuration, totalIntervals: totalIntervals)

        // Calculate REMAINING workout duration based on completed intervals
        let workoutStart = workoutStartDate ?? Date()
        let remainingIntervals = totalIntervals - currentInterval + 1 // +1 because currentInterval is 1-indexed
        let remainingWorkoutDuration = TimeInterval(remainingIntervals) * intervalDuration

        // Use accumulated totalPausedTime for consistency
        let workoutEnd = workoutStart.addingTimeInterval(remainingWorkoutDuration + totalPausedTime)

        let initialState = walk_liveAttributes.ContentState(
            isPaused: isPaused,
            workoutStartDate: workoutStart,
            workoutEndDate: workoutEnd,
            pauseDate: pauseDate,
            totalPausedTime: totalPausedTime,
            countsDown: true
        )

        do {
            liveActivity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: nil),
                pushType: nil
            )
            print("Live Activity started successfully with ID: \(liveActivity?.id ?? "N/A")")
        } catch {
            print("Error starting Live Activity: \(error.localizedDescription)")
        }
    }

    private func updateLiveActivityImmediate() async {
        guard let activity = liveActivity else {
            print("⚠️ No live activity found to update")
            return
        }

        print("🔄 Updating live activity immediately...")
        print("📊 Update data: Paused: \(isPaused), Time remaining: \(timeRemaining)")

        // Calculate REMAINING workout duration based on completed intervals
        let workoutStart = workoutStartDate ?? Date()
        let remainingIntervals = totalIntervals - currentInterval + 1 // +1 because currentInterval is 1-indexed
        let remainingWorkoutDuration = TimeInterval(remainingIntervals) * intervalDuration

        // Use accumulated totalPausedTime for consistency
        let workoutEnd = workoutStart.addingTimeInterval(remainingWorkoutDuration + totalPausedTime)

        let updatedState = walk_liveAttributes.ContentState(
            isPaused: isPaused,
            workoutStartDate: workoutStart,
            workoutEndDate: workoutEnd,
            pauseDate: pauseDate,
            totalPausedTime: totalPausedTime,
            countsDown: true
        )

        await activity.update(ActivityContent(state: updatedState, staleDate: nil))
        print("✅ Live Activity update sent successfully.")
    }

    private func updateLiveActivity() {
        Task {
            await updateLiveActivityImmediate()
        }
    }

    private func endLiveActivity() {
        Task {
            let workoutStart = workoutStartDate ?? Date()
            let finalState = walk_liveAttributes.ContentState(
                isPaused: true,
                workoutStartDate: workoutStart,
                workoutEndDate: workoutStart, // Set end date to start date to show completion
                pauseDate: Date(),
                totalPausedTime: totalPausedTime,
                countsDown: true
            )
            await liveActivity?.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
            liveActivity = nil
            print("Live Activity ended.")
        }
    }
}