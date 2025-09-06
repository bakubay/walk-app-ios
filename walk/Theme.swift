import SwiftUI

enum Theme {
    // MARK: - Spacing Constants
    enum Spacing {
        static let section: CGFloat = 40
        static let element: CGFloat = 28
        static let group: CGFloat = 24
        static let item: CGFloat = 20
        static let compact: CGFloat = 16
        static let tight: CGFloat = 12
        static let mini: CGFloat = 8
    }

    // MARK: - Padding Constants
    enum Padding {
        static let horizontal: CGFloat = 20
        static let vertical: CGFloat = 24
    }

    // MARK: - Background Colors
    static let background = Color(hex: "#FFFFFF")           // Pure white background
    static let backgroundSecondary = Color(hex: "#F8FAFC")  // Light gray background
    static let backgroundTertiary = Color(hex: "#F1F5F9")   // Card backgrounds
    
    // MARK: - Primary Colors
    static let primary = Color(hex: "#10B981")              // Emerald green
    static let secondary = Color(hex: "#059669")            // Darker emerald
    static let accent = Color(hex: "#F59E0B")               // Amber accent
    
    // MARK: - Text Colors
    static let textPrimary = Color(hex: "#1E293B")          // Dark slate
    static let textSecondary = Color(hex: "#64748B")        // Medium slate
    static let textTertiary = Color(hex: "#94A3B8")         // Light slate
    
    // MARK: - State Colors
    static let success = Color(hex: "#10B981")              // Emerald green
    static let warning = Color(hex: "#F59E0B")              // Amber
    static let error = Color(hex: "#EF4444")                // Red
    static let info = Color(hex: "#14B8A6")                 // Teal
    
    // MARK: - Interactive Elements
    static let buttonPrimary = Color(hex: "#10B981")        // Primary button (green)
    static let buttonSecondary = Color(hex: "#F1F5F9")      // Secondary button
    static let buttonDestructive = Color(hex: "#EF4444")    // Destructive button
    
    // MARK: - Borders & Dividers
    static let border = Color(hex: "#E2E8F0")               // Light border
    static let separator = Color(hex: "#E2E8F0")            // Separator line
    static let shadow = Color(hex: "#000000").opacity(0.1)  // Shadow color

    // MARK: - Fonts
    static func regularFont(size: CGFloat) -> Font {
        .system(size: size, weight: .regular)
    }

    static func boldFont(size: CGFloat) -> Font {
        .system(size: size, weight: .bold)
    }
}

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Haptic Feedback Helper
func playHapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
    let generator = UIImpactFeedbackGenerator(style: style)
    generator.impactOccurred()
}
