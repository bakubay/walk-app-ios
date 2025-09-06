//
//  walkApp.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import SwiftData

@main
struct walkApp: App {
    // Create the manager once and pass it into the environment
    @StateObject private var manager = WorkoutSessionManager.shared
    @StateObject private var muteManager = MuteManager.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(manager) // Inject into the environment
                .environmentObject(muteManager) // Inject mute manager into the environment
        }
        .modelContainer(for: WorkoutRecord.self)
    }
}
