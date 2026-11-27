import SwiftUI
import Combine

/// App design system theme constants, colors, and layout metrics.
public struct AppTheme {
    // Primary brand colors matching the mockup
    public static let primaryBlue = Color(red: 0.12, green: 0.44, blue: 0.98) // #1F70FA vibrant blue
    public static let darkBackground = Color(red: 0.08, green: 0.09, blue: 0.12)
    public static let pillBackground = Color(UIColor.systemGray6)
    public static let textPrimary = Color.primary
    public static let textSecondary = Color.secondary
    public static let cardBackground = Color(UIColor.secondarySystemBackground)
    public static let searchBarBackground = Color(UIColor.tertiarySystemFill)

    // Corner radius metrics
    public static let cornerRadiusSmall: CGFloat = 8
    public static let cornerRadiusMedium: CGFloat = 14
    public static let cornerRadiusLarge: CGFloat = 20
    public static let cornerRadiusPill: CGFloat = 24

    // Spacing
    public static let paddingSmall: CGFloat = 8
    public static let paddingMedium: CGFloat = 16
    public static let paddingLarge: CGFloat = 24
}

public extension Color {
    static let appPrimary = AppTheme.primaryBlue
    static let appCardBg = AppTheme.cardBackground
}

/// Manages app-wide theme switching (Light / Dark mode) with persistence in UserDefaults.
public final class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()

    private let themeKey = "App_Theme_IsDarkMode_Key"

    @Published public var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: themeKey)
        }
    }

    public var colorScheme: ColorScheme {
        isDarkMode ? .dark : .light
    }

    private init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: themeKey)
    }

    public func toggleTheme() {
        isDarkMode.toggle()
    }

    public func setDarkMode(_ enabled: Bool) {
        isDarkMode = enabled
    }
}
