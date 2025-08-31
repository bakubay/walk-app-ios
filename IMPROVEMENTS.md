# Code Improvement Suggestions

This document outlines suggestions for improving the Walk app's codebase. The current code is well-structured and functional, but these changes could enhance its robustness, maintainability, and adherence to modern SwiftUI practices.

---

### 1. Centralize State Management with `@EnvironmentObject`

**Observation:**
Currently, `ContentView` and `SettingsView` both create their own instance of `WorkoutSessionManager` using `@StateObject` and `@ObservedObject` respectively. While this works, it's not ideal for a singleton that represents a global state.

**Suggestion:**
Inject `WorkoutSessionManager.shared` as an environment object at the root of the app. This ensures that all views are looking at the exact same instance and simplifies view initializers.

**Benefits:**
-   **Single Source of Truth:** Guarantees that all views are reacting to the same data model.
-   **Cleaner Views:** Removes the need for views to know about the singleton's `shared` instance.
-   **Improved Previews:** Makes it easier to provide mock data for previews.

**Implementation:**

**In `walkApp.swift`:**
```swift
@main
struct walkApp: App {
    // Create the manager once and pass it into the environment
    @StateObject private var manager = WorkoutSessionManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager) // Inject into the environment
        }
        .modelContainer(for: WorkoutRecord.self)
    }
}
```

**In `ContentView.swift` and `SettingsView.swift`:**
```swift
// Replace @StateObject or @ObservedObject with @EnvironmentObject
@EnvironmentObject private var manager: WorkoutSessionManager
```

---

### 2. Decouple Views with a ViewModel for Settings

**Observation:**
`SettingsView` directly interacts with `WorkoutSessionManager`. This creates a tight coupling between the view and a complex manager class.

**Suggestion:**
Create a simple `SettingsViewModel` that is specific to the `SettingsView`. This ViewModel can be initialized with the current settings from the manager and can be responsible for validating and saving the new settings.

**Benefits:**
-   **Separation of Concerns:** The view is only responsible for displaying data and capturing user input, while the ViewModel handles the logic.
-   **Easier Testing:** The ViewModel can be tested independently of the view and the `WorkoutSessionManager`.
-   **Improved Reusability:** The view becomes more reusable as it's no longer tied to a specific manager.

**Implementation:**

**Create `SettingsViewModel.swift`:**
```swift
class SettingsViewModel: ObservableObject {
    @Published var intervalDurationMinutes: Double
    @Published var totalIntervals: Int

    private let manager: WorkoutSessionManager

    init(manager: WorkoutSessionManager) {
        self.manager = manager
        self.intervalDurationMinutes = manager.getIntervalDuration() / 60
        self.totalIntervals = manager.getTotalIntervals()
    }

    func save() {
        let durationInSeconds = intervalDurationMinutes * 60
        manager.updateWorkoutSettings(duration: durationInSeconds, intervals: totalIntervals)
    }
}
```

**In `SettingsView.swift`:**
```swift
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: SettingsViewModel

    init(manager: WorkoutSessionManager) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(manager: manager))
    }

    var body: some View {
        // ... UI binds to viewModel properties ...
        // The save button calls viewModel.save()
    }
}
```

---

### 3. Refine `StatsView` for Performance

**Observation:**
The `currentStreak` and `longestStreak` properties in `StatsView` are computed every time the view is rendered. For a large number of workouts, these calculations could become slow.

**Suggestion:**
Since the `workouts` array is the source of truth, the calculation is necessary. However, the logic can be slightly optimized, and it's worth being aware of this as a potential performance bottleneck if the dataset grows significantly. The current implementation is fine for a few hundred entries, but for thousands, you might consider caching the result or moving the calculation to a background thread.

**Implementation (Minor Optimization):**
The current streak logic can be simplified.

```swift
private var currentStreak: Int {
    guard !workouts.isEmpty else { return 0 }

    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    
    // Create a set of unique, sorted workout days
    let workoutDays = Set(workouts.map { calendar.startOfDay(for: $0.date) })

    var streak = 0
    var dateToCheck = today

    // If there's no workout today, check yesterday. If none yesterday, streak is 0.
    if !workoutDays.contains(today) {
        dateToCheck = calendar.date(byAdding: .day, value: -1, to: today)!
        if !workoutDays.contains(dateToCheck) {
            return 0
        }
    }

    // Iterate backwards from dateToCheck
    while workoutDays.contains(dateToCheck) {
        streak += 1
        dateToCheck = calendar.date(byAdding: .day, value: -1, to: dateToCheck)!
    }
    
    return streak
}
```

---

### 4. Use Constants for Magic Numbers and Strings

**Observation:**
The code uses several "magic numbers" (e.g., `180` for default duration) and strings (e.g., `UserDefaults` keys) directly in the code.

**Suggestion:**
Define these as static constants in an appropriate scope. This makes the code easier to read and maintain.

**Benefits:**
-   **Readability:** `WorkoutSettings.defaultDuration` is more descriptive than `180`.
-   **Maintainability:** If a value needs to be changed, you only have to change it in one place.

**Implementation:**

**In `WorkoutSessionManager.swift`:**
```swift
final class WorkoutSessionManager: ObservableObject {
    private enum Constants {
        static let defaultIntervalDuration: TimeInterval = 180
        static let defaultTotalIntervals: Int = 10
    }

    private enum UserDefaultsKeys {
        // ... existing keys
    }

    // ... in loadSettings()
    self.intervalDuration = savedDuration > 0 ? savedDuration : Constants.defaultIntervalDuration
    self.totalIntervals = savedIntervals > 0 ? savedIntervals : Constants.defaultTotalIntervals
}
```

---

### 5. Clean Up Debug Code

**Observation:**
`ContentView` contains a debug section with test buttons. This is great for development but should be removed from production builds.

**Suggestion:**
Use a compiler directive to ensure this code is only included in `DEBUG` builds.

**Implementation:**

**In `ContentView.swift`:**
```swift
#if DEBUG
// Debug section at the bottom
VStack(spacing: 8) {
    // ... your debug UI
}
.padding(.top, 20)
#endif
```
