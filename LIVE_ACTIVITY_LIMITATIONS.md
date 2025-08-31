# Live Activity Limitations and Solutions

This document outlines the known limitations and edge cases of the Live Activity implementation in the Walk app. Understanding these is crucial for future development and for providing clear user support.

---

### 1. Issue: User Force-Quits the App

This is the most significant and unavoidable limitation.

-   **Problem:** If a user manually force-quits the app (by swiping it up from the app switcher), the app's process is immediately terminated by iOS.
-   **Impact:** The `WorkoutSessionManager` stops running instantly. The Live Activity on the Lock Screen will continue its countdown to the last known `endDate`, but it will not receive any further updates. It cannot advance to the next interval, play a chime, or know when the workout is complete. The workout effectively stops progressing.
-   **Solution / Mitigation:**
    -   **Technical:** This is a hard system-level limitation. There is no way for an app to run code after it has been force-quit.
    -   **User-Facing:** The solution is user education. If users report this issue, they should be advised not to force-quit the app while a workout is in progress. A simple message in an FAQ or help section can clarify this: *"For the timer to work correctly, please avoid swiping the app closed from the app switcher during a workout."*

---

### 2. Issue: "More Frequent Updates" Disabled by User

The smoothness of the live timer is dependent on a user-configurable system setting.

-   **Problem:** In the iPhone's Settings, users can disable "More Frequent Updates" for Live Activities to conserve battery.
-   **Impact:** When this setting is disabled, iOS will only update the Live Activity periodically (e.g., once a minute) instead of every second. This will make the timer on the Lock Screen appear to jump in large increments rather than counting down smoothly. The workout's total time remains accurate, but the real-time display is degraded.
-   **Solution / Mitigation:**
    -   **Technical:** The app's implementation is correct. We provide the `endDate` and the system does its best to count down based on user settings. We cannot override this.
    -   **User-Facing:** This is another case for user education. If a user complains about a "jumpy" timer, they can be directed to check this setting: *"For a smooth countdown, please ensure 'More Frequent Updates' is enabled for Live Activities in your iPhone's Settings."*

---

### 3. Issue: System App Termination (Memory Pressure)

iOS can terminate background apps to free up resources.

-   **Problem:** If the app is in the background during a workout and the user starts a resource-intensive task (like a graphically demanding game), iOS may terminate the Walk app's process to reclaim memory.
-   **Impact:** The immediate impact is the same as a force-quit: the Live Activity stops receiving updates.
-   **Solution / Mitigation:**
    -   **Technical:** This scenario is handled gracefully by our state restoration logic. The `WorkoutSessionManager` saves its state (`isWorkoutActive`, `timeRemaining`, `currentInterval`, etc.) to `UserDefaults` whenever a change occurs.
    -   **Recovery:** When the user re-opens the app, the `restoreState()` function is called. It detects that a workout was in progress, recalculates the time that has passed, syncs the state, and immediately restarts the Live Activity. The user can seamlessly continue their workout.

---

### 4. Issue: Minor Timer Desynchronization on App Resume

A brief visual inconsistency can occur when returning to the app.

-   **Problem:** The Live Activity (running in a separate process) and the in-app `Timer` can drift by a fraction of a second, especially if the app has been in the background for an extended period.
-   **Impact:** When the user brings the app to the foreground, they might notice a brief flicker or a one-second "jump" as the in-app UI synchronizes with the true `endDate`.
-   **Solution / Mitigation:**
    -   **Technical:** The `syncTimerWithActualTime()` function, which is called when the app enters the foreground, is the correct solution. It immediately reconciles any time difference. While a minor visual artifact might occur, the workout's integrity and timing remain accurate. This is an accepted trade-off for maintaining accuracy.
