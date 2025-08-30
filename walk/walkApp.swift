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
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: WorkoutRecord.self)
    }
}
