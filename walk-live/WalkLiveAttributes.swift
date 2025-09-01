import ActivityKit
import Foundation

// MARK: - Walk Live Activity Attributes
public struct walk_liveAttributes: ActivityAttributes, Codable, Hashable {
    public struct ContentState: Codable, Hashable {
        public var isPaused: Bool
        public var workoutStartDate: Date
        public var workoutEndDate: Date
        public var pauseDate: Date?
        public var totalPausedTime: TimeInterval
        public var countsDown: Bool

        public init(isPaused: Bool, workoutStartDate: Date, workoutEndDate: Date, pauseDate: Date? = nil, totalPausedTime: TimeInterval = 0, countsDown: Bool = true) {
            self.isPaused = isPaused
            self.workoutStartDate = workoutStartDate
            self.workoutEndDate = workoutEndDate
            self.pauseDate = pauseDate
            self.totalPausedTime = totalPausedTime
            self.countsDown = countsDown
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
