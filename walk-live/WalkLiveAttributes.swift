import ActivityKit
import Foundation

// MARK: - Walk Live Activity Attributes
public struct walk_liveAttributes: ActivityAttributes, Codable, Hashable {
    public struct ContentState: Codable, Hashable {
        public var isPaused: Bool

        public init(isPaused: Bool) {
            self.isPaused = isPaused
        }
    }

    // Fixed non-changing properties about your activity go here!
    public var name: String
    public var intervalDuration: TimeInterval
    public var totalIntervals: Int
    
    public init(name: String, intervalDuration: TimeInterval, totalIntervals: Int) {
        self.name = name
        self.intervalDuration = intervalDuration
        self.totalIntervals = totalIntervals
    }
}
