# Walk: Interval Workout Timer

Walk is a sophisticated iOS app designed for high-intensity interval training (HIIT) workouts. It provides a clean, intuitive interface for creating and managing interval-based walking or running workouts, with advanced features like Live Activities, progress tracking, and comprehensive workout history.

## ✨ Features

### 🏃‍♂️ Core Workout Features
- **Customizable Intervals:** Configure workout duration (30 seconds to 10 minutes per interval) and number of intervals (1-30)
- **Alternating Pace Training:** Automatic switching between "Fast" and "Slow" intervals for optimal HIIT training
- **Real-time Visual Feedback:** Circular progress indicator shows remaining time for each interval
- **Haptic Feedback:** Tactile notifications when switching between intervals
- **Audio Cues:** Optional sound alerts when intervals change

### 📱 Live Activity & Background Support
- **Lock Screen Tracking:** Live Activities display current interval, time remaining, and progress
- **Dynamic Island Integration:** Compact workout status on supported devices
- **Background Operation:** Continues running when app is not active
- **Audio Session Management:** Maintains background execution through silent audio playback
- **State Preservation:** Automatically saves and restores workout state

### 📊 Progress Tracking & Analytics
- **Workout History:** Complete record of all completed workouts with timestamps
- **Streak Tracking:** Daily workout streak counter with flame icon indicator
- **Comprehensive Stats:** View workout statistics, durations, and interval counts
- **Calendar View:** Visual calendar showing workout days
- **Progress Visualization:** Charts and graphs for workout trends

### 🎨 User Experience
- **Clean, Modern UI:** SwiftUI-based interface with carefully crafted design system
- **Dark/Light Mode Support:** Automatic theme adaptation
- **Silent Mode Detection:** Warns users if phone is on silent mode
- **Onboarding Flow:** Guided introduction for new users
- **Intuitive Controls:** Simple start/pause/resume/stop buttons

### ⚙️ Customization & Settings
- **Interval Duration:** Adjustable from 30 seconds to 10 minutes
- **Number of Intervals:** Configurable from 1 to 30 intervals
- **Real-time Settings:** Modify workout parameters (settings disabled during active workouts)

## 🚀 Getting Started

### Prerequisites
- iOS 16.0 or later
- Xcode 15.0 or later
- Swift 5.9 or later

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/walk.git
   cd walk
   ```

2. **Open in Xcode:**
   ```bash
   open walk.xcodeproj
   ```

3. **Build and Run:**
   - Select your target device/simulator
   - Press `Cmd + R` to build and run

### First Workout Setup

1. **Launch the app** and tap the help icon (?) to view the onboarding guide
2. **Configure your workout** in Settings:
   - Set interval duration (recommended: 2-3 minutes for beginners)
   - Choose number of intervals (recommended: 8-12 for a 20-30 minute workout)
3. **Start your workout** by tapping "Start Workout"
4. **Monitor progress** via the circular timer and interval indicators
5. **Use Live Activity** on your lock screen for hands-free tracking

## 🏗️ Architecture & Technical Details

### Core Components

- **WorkoutSessionManager:** Singleton managing workout state, timing, and Live Activities
- **MainTabView:** Primary navigation with Workout, Progress, and Settings tabs
- **WorkoutView:** Main workout interface with circular timer and controls
- **ProgressView:** Statistics, history, and calendar views
- **SettingsView:** Workout configuration and customization

### Key Technologies

- **SwiftUI:** Declarative UI framework for modern, responsive interfaces
- **SwiftData:** Native persistence framework for workout history storage
- **ActivityKit:** Live Activities for lock screen and Dynamic Island integration
- **AVFoundation:** Audio session management for background execution
- **Combine:** Reactive programming for state management
- **UserDefaults:** Settings persistence and app state restoration

### Background Operation Strategy

The app employs a sophisticated background operation strategy:

1. **Audio Session Configuration:** Uses `AVAudioSession` with `.playback` category
2. **Silent Audio Playback:** Maintains background execution through continuous silent audio
3. **Timer Management:** High-precision `DispatchSourceTimer` for interval tracking
4. **State Serialization:** Comprehensive state saving to `UserDefaults`
5. **Live Activity Updates:** Continuous synchronization with system Live Activities

### Data Persistence

- **SwiftData Integration:** Workout records stored in local SwiftData container
- **Automatic Migration:** Schema versioning for future updates
- **Query Optimization:** Efficient data retrieval for statistics and history

## 📱 Screenshots

*Screenshots will be added here once the app is available in the App Store or TestFlight*

## 🔧 Development

### Project Structure

```
walk/
├── walk/                    # Main app target
│   ├── Assets.xcassets/    # App icons and colors
│   ├── Views/              # SwiftUI views
│   ├── Models/             # Data models
│   ├── Managers/           # Business logic
│   └── Theme/              # Design system
├── walk-live/              # Widget extension
│   └── Live Activity/      # Dynamic Island support
└── walk.xcodeproj/         # Xcode project files
```

### Building for Development

1. **Dependencies:** All dependencies are managed through Swift Package Manager
2. **Targets:** Main app target (`walk`) and Live Activity extension (`walk-live`)
3. **Minimum Deployment:** iOS 16.0+ for Live Activities support

### Testing

- **Unit Tests:** Core logic testing for WorkoutSessionManager
- **UI Tests:** Interface testing for critical user flows
- **Preview Tests:** SwiftUI preview validation

## 🤝 Contributing

We welcome contributions! Please follow these guidelines:

1. **Fork the repository** and create your feature branch
2. **Follow Swift conventions** and the existing code style
3. **Add tests** for new functionality
4. **Update documentation** including this README
5. **Submit a pull request** with a clear description of changes

### Development Setup

1. Ensure you have Xcode 15.0+ installed
2. Clone your fork: `git clone https://github.com/yourusername/walk.git`
3. Open `walk.xcodeproj` in Xcode
4. Build and run on iOS 16.0+ simulator or device

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with SwiftUI and modern iOS frameworks
- Inspired by interval training methodologies
- Designed for accessibility and ease of use

---

**Made with ❤️ for fitness enthusiasts who want to make every workout count.**
