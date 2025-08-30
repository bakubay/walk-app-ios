import ActivityKit
import Combine
import SwiftUI

struct walk_liveAttributes: ActivityAttributes, Codable {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
        var timeRemaining: TimeInterval
        var currentInterval: Int
        var totalIntervals: Int
        var isPaused: Bool
        var endDate: Date
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
    var intervalDuration: TimeInterval
}
