//
//  WorkoutRecord.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import Foundation
import SwiftData

@Model
final class WorkoutRecord {
    @Attribute(.unique) var id: UUID
    var date: Date
    var totalIntervals: Int
    var intervalDuration: TimeInterval
    
    init(date: Date, totalIntervals: Int, intervalDuration: TimeInterval) {
        self.id = UUID()
        self.date = date
        self.totalIntervals = totalIntervals
        self.intervalDuration = intervalDuration
    }
    
    var totalDuration: TimeInterval {
        return TimeInterval(totalIntervals) * intervalDuration
    }
}
