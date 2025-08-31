# Walk: Interval Workout Timer

Walk is a simple yet powerful iOS app designed for interval-based workouts. It provides a clean interface to start, pause, and stop your workout sessions, and it keeps you updated on your progress with a Live Activity on your lock screen and in the Dynamic Island.

## Features

- **Interval-based workouts:** The app is designed for workouts that consist of multiple intervals of a fixed duration.
- **Simple controls:** Easily start, pause, resume, and stop your workouts with a single tap.
- **Live Activity:** Track your workout progress directly from your lock screen or the Dynamic Island.
- **Workout history:** The app saves your completed workouts, allowing you to track your progress over time.
- **Background operation:** The app continues to run in the background, so you can listen to music or use other apps without interrupting your workout.

## How it Works

The app uses a combination of technologies to provide a seamless workout experience:

- **SwiftUI:** The user interface is built with SwiftUI, providing a clean and modern look.
- **SwiftData:** Workout history is stored using SwiftData, a modern persistence framework for Swift.
- **Live Activities:** The app uses the ActivityKit framework to display a Live Activity, which allows it to show real-time updates on the lock screen and in the Dynamic Island.

### Background Operation

To ensure that your workout continues uninterrupted when the app is in the background, we use the following techniques:

1.  **Audio Session:** We configure an `AVAudioSession` with the `.playback` category. This tells iOS that the app is playing audio, which allows it to continue running in the background. We play a silent audio file to maintain this state without disturbing the user.
2.  **Timer:** A `Timer` is used to update the workout state every second. This ensures that the workout progresses even when the app is not in the foreground.
3.  **State Restoration:** The app saves its state to `UserDefaults` when it goes to the background. If the app is terminated by the system, it can restore its state on the next launch, allowing you to resume your workout from where you left off.
4.  **Live Activity Updates:** The `WorkoutSessionManager` continuously updates the Live Activity with the latest workout state. This ensures that the information displayed on the lock screen and in the Dynamic Island is always up-to-date.

## Technologies Used

- SwiftUI
- SwiftData
- ActivityKit (Live Activities)
- AVFoundation (for background audio)
