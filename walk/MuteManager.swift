//
//  MuteManager.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import Foundation
import AVFoundation
import AudioToolbox
import UIKit

class MuteManager: NSObject, ObservableObject {

    // MARK: Properties

    /// Shared instance
    static let shared = MuteManager()

    /// Sound URL for mute sound (created programmatically)
    private var soundUrl: URL? {
        return createSilentSoundFile()
    }

    /// Current mute state
    @Published private(set) var isMute = false

    /// Currently playing? used when returning from the background
    public private(set) var isPlaying = false

    /// Sound is scheduled
    private var isScheduled = false

    /// State of detection - paused when in background
    public var isPaused = false {
        didSet {
            if !self.isPaused && oldValue && !self.isPlaying {
                self.schedulePlaySound()
            }
        }
    }

    /// SystemSoundID for mute detection sound
    private var soundId: SystemSoundID = 0

    /// Time difference between start and finish of mute sound
    private var interval: TimeInterval = 0

    /// Has completed initial check after app launch
    private var hasCompletedInitialCheck = false

    // MARK: Methods

    /// Creates a silent sound file programmatically (0.5 seconds at 44.1kHz)
    private func createSilentSoundFile() -> URL? {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let fileURL = cacheDir.appendingPathComponent("mute.wav")

        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL
        }

        // Create a proper 0.5-second silent WAV file (44.1kHz, 16-bit, mono)
        // This gives us much more reliable mute detection than the tiny original file
        guard let audioData = createSilentWAVData(duration: 0.5, sampleRate: 44100) else {
            return nil
        }

        do {
            try audioData.write(to: fileURL)
            return fileURL
        } catch {
            return nil
        }
    }

    /// Creates WAV data for a silent audio file
    private func createSilentWAVData(duration: TimeInterval, sampleRate: Double) -> Data? {
        let numSamples = Int(duration * sampleRate)
        let numChannels: UInt16 = 1 // Mono
        let bitsPerSample: UInt16 = 16
        let bytesPerSample = Int(bitsPerSample / 8)
        let blockAlign = numChannels * bitsPerSample / 8
        let byteRate = UInt32(sampleRate) * UInt32(blockAlign)

        // WAV header (44 bytes)
        var header = Data()

        // RIFF chunk
        header.append("RIFF".data(using: .ascii)!)
        let fileSize = UInt32(36 + numSamples * bytesPerSample)
        header.append(withUnsafeBytes(of: fileSize) { Data($0) })

        // WAVE chunk
        header.append("WAVE".data(using: .ascii)!)

        // fmt chunk
        header.append("fmt ".data(using: .ascii)!)
        header.append(withUnsafeBytes(of: UInt32(16)) { Data($0) }) // Chunk size
        header.append(withUnsafeBytes(of: UInt16(1)) { Data($0) }) // PCM format
        header.append(withUnsafeBytes(of: numChannels) { Data($0) })
        header.append(withUnsafeBytes(of: UInt32(sampleRate)) { Data($0) })
        header.append(withUnsafeBytes(of: byteRate) { Data($0) })
        header.append(withUnsafeBytes(of: blockAlign) { Data($0) })
        header.append(withUnsafeBytes(of: bitsPerSample) { Data($0) })

        // data chunk
        header.append("data".data(using: .ascii)!)
        let dataSize = UInt32(numSamples * bytesPerSample)
        header.append(withUnsafeBytes(of: dataSize) { Data($0) })

        // Silent audio data (all zeros for 16-bit samples)
        let silentData = Data(repeating: 0, count: numSamples * bytesPerSample)

        return header + silentData
    }

    // MARK: Init

    private override init() {
        super.init()

        guard let soundUrl = self.soundUrl else {
            return
        }

        self.soundId = 1

        if AudioServicesCreateSystemSoundID(soundUrl as CFURL, &self.soundId) == kAudioServicesNoError {
            var yes: UInt32 = 1
            AudioServicesSetProperty(kAudioServicesPropertyIsUISound,
                                     UInt32(MemoryLayout.size(ofValue: self.soundId)),
                                     &self.soundId,
                                     UInt32(MemoryLayout.size(ofValue: yes)),
                                     &yes)

            // Only check once after app launch
            self.performInitialCheck()
        } else {
            self.soundId = 0
        }

        // Notifications
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(MuteManager.didEnterBackground(_:)),
                                               name: UIApplication.didEnterBackgroundNotification,
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(MuteManager.willEnterForeground(_:)),
                                               name: UIApplication.willEnterForegroundNotification,
                                               object: nil)
    }

    deinit {
        if self.soundId != 0 {
            AudioServicesRemoveSystemSoundCompletion(self.soundId)
            AudioServicesDisposeSystemSoundID(self.soundId)
        }
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: Notification Handlers

    @objc private func didEnterBackground(_ sender: Any) {
        self.isPaused = true
    }

    @objc private func willEnterForeground(_ sender: Any) {
        self.isPaused = false
    }

    // MARK: Methods

    /// Performs initial mute check after app launch
    private func performInitialCheck() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.playSound()
        }
    }

    /// Schedules mute sound to be played
    private func schedulePlaySound() {
        /// Don't schedule a new one if we already have one queued or have completed initial check
        if self.isScheduled || self.hasCompletedInitialCheck { return }

        self.isScheduled = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isScheduled = false

            /// Don't play if we're paused
            if self.isPaused {
                return
            }

            self.playSound()
        }
    }

    /// Plays mute sound
    private func playSound() {
        if !self.isPaused && !self.isPlaying && self.soundId != 0 {
            self.interval = Date.timeIntervalSinceReferenceDate
            self.isPlaying = true
            AudioServicesPlaySystemSoundWithCompletion(self.soundId) { [weak self] in
                self?.soundFinishedPlaying()
            }
        }
    }

    /// Called when AudioToolbox finished playing sound
    private func soundFinishedPlaying() {
        self.isPlaying = false

        let elapsed = Date.timeIntervalSinceReferenceDate - self.interval
        // With a 0.5s sound file, muted devices play much faster (< 0.05s) than unmuted (> 0.3s)
        let detectedMute = elapsed < 0.05

        // Update mute state
        DispatchQueue.main.async {
            let oldState = self.isMute
            self.isMute = detectedMute
            self.hasCompletedInitialCheck = true

            #if DEBUG
            print("Mute detection: Device is \(detectedMute ? "muted" : "not muted") (elapsed: \(String(format: "%.3f", elapsed))s out of 0.5s)")
            if oldState != detectedMute {
                print("🔄 MUTE STATE CHANGED: \(oldState) → \(detectedMute)")
            }
            #endif
        }
    }

    /// Manually trigger a mute check
    func checkMuteStatus() {
        self.hasCompletedInitialCheck = false
        self.playSound()
    }
}
