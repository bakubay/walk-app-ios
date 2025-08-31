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

    // MARK: - Primary Colors
    static let sapphireBlue = Color(hex: "#1A365D")   // Primary brand color, main actions, progress - deep navy for sophistication
    static let champagneGold = Color(hex: "#D4AF37") // Accent color, highlights, premium gold accents

    // MARK: - Neutral Colors
    static let ivoryCream = Color(hex: "#F8F6F0")     // Light background, cards, borders - elegant cream
    static let pearlWhite = Color(hex: "#FAF9F7")    // Very light backgrounds, inputs - soft pearl
    static let alabaster = Color(hex: "#FCFBF8")     // Primary background, modals - pure luxury

    // MARK: - Accent Colors
    static let rubyRed = Color(hex: "#8B2635")       // Error states, delete actions - deep burgundy for elegance

    // MARK: - Semantic Colors (for backwards compatibility and common usage)
    static let background = alabaster
    static let primaryText = Color.primary
    static let accentBlue = sapphireBlue
    static let accentGold = champagneGold
    static let accentRed = rubyRed

    // MARK: - Usage-Specific Colors (following THEME.md guidelines)
    enum Button {
        static let primary = sapphireBlue
        static let secondary = champagneGold
        static let destructive = rubyRed
    }

    enum Background {
        static let primary = alabaster
        static let secondary = ivoryCream
        static let tertiary = pearlWhite
    }

    enum State {
        static let success = sapphireBlue
        static let warning = champagneGold
        static let error = rubyRed
    }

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
