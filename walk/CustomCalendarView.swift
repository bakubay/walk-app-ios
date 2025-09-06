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
        calendarView.calendar = Calendar.current
        calendarView.delegate = context.coordinator
        
        // Set selection behavior
        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        calendarView.selectionBehavior = selection
        
        // Style the calendar with our theme
        calendarView.backgroundColor = .clear
        calendarView.tintColor = UIColor(Theme.secondary)
        
        // Prevent the calendar from expanding horizontally and breaking the layout
        calendarView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        calendarView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        
        return calendarView
    }
    
    func updateUIView(_ uiView: UICalendarView, context: Context) {
        // Force reload decorations when workout dates change
        if !workoutDates.isEmpty {
            uiView.reloadDecorations(forDateComponents: Array(workoutDates), animated: true)
        }
        // Also try to reload the entire calendar view to ensure decorations appear
        DispatchQueue.main.async {
            uiView.setNeedsDisplay()
        }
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
            // Normalize the incoming date components to ensure a correct comparison.
            var componentsToCompare = DateComponents()
            componentsToCompare.year = dateComponents.year
            componentsToCompare.month = dateComponents.month
            componentsToCompare.day = dateComponents.day

            // Check if the normalized date is in our set of workout dates.
            if parent.workoutDates.contains(where: { workoutComponents in
                workoutComponents.year == componentsToCompare.year &&
                workoutComponents.month == componentsToCompare.month &&
                workoutComponents.day == componentsToCompare.day
            }) {
                // Use a filled circle SF Symbol as decoration for better visibility
                return .image(UIImage(systemName: "circle.fill"), color: UIColor(Theme.secondary))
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
        }
        
        func dateSelection(_ selection: UICalendarSelectionSingleDate, canSelectDate dateComponents: DateComponents?) -> Bool {
            // Allow selection for all dates.
            return true
        }
    }
}
