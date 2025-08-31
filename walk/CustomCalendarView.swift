//
//  CustomCalendarView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI
import UIKit

struct CustomCalendarView: UIViewRepresentable {
    @Binding var selectedDate: Date?
    let workoutDates: Set<DateComponents>
    
    func makeUIView(context: Context) -> UICalendarView {
        let calendarView = UICalendarView()
        calendarView.calendar = Calendar(identifier: .gregorian)
        calendarView.delegate = context.coordinator
        
        // Set selection behavior
        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        calendarView.selectionBehavior = selection
        
        // Style the calendar with our theme
        calendarView.backgroundColor = UIColor(Theme.Background.secondary)
        calendarView.tintColor = UIColor(Theme.accentBlue)
        calendarView.layer.cornerRadius = 16
        calendarView.layer.shadowColor = UIColor.black.cgColor
        calendarView.layer.shadowOffset = CGSize(width: 0, height: 2)
        calendarView.layer.shadowRadius = 8
        calendarView.layer.shadowOpacity = 0.1
        
        return calendarView
    }
    
    func updateUIView(_ uiView: UICalendarView, context: Context) {
        // Force reload decorations when workout dates change
        uiView.reloadDecorations(forDateComponents: Array(workoutDates), animated: true)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Coordinator
    
    class Coordinator: NSObject, UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {
        var parent: CustomCalendarView
        
        init(_ parent: CustomCalendarView) {
            self.parent = parent
        }
        
        // MARK: - UICalendarViewDelegate (for decorations)
        
        @MainActor
        func calendarView(_ calendarView: UICalendarView, decorationFor dateComponents: DateComponents) -> UICalendarView.Decoration? {
            // Check if the date being rendered by the calendar is in our set of workout dates.
            if parent.workoutDates.contains(dateComponents) {
                // Create a more sophisticated decoration using our theme colors
                return .default(color: UIColor(Theme.accentBlue), size: .large)
            } else {
                return nil
            }
        }
        
        // MARK: - UICalendarSelectionSingleDateDelegate (for selection)
        
        func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
            guard let dateComponents = dateComponents else {
                parent.selectedDate = nil
                return
            }
            // Convert the selected DateComponents back to a Date and update the binding.
            parent.selectedDate = Calendar.current.date(from: dateComponents)
            
            // Add haptic feedback for premium feel
            playHapticFeedback(.light)
        }
        
        func dateSelection(_ selection: UICalendarSelectionSingleDate, canSelectDate dateComponents: DateComponents?) -> Bool {
            // Allow selection for all dates.
            return true
        }
    }
}
