import Foundation
import Ignite

struct AccessibilityUpTo11Theme: Theme {
    var colorScheme: ColorScheme = .light
    
    // Custom colors for light mode
    var background: Color {
        return Color(hex: "#FCF9F4") // Light page background
    }
    
    var secondaryBackground: Color {
        return Color(hex: DesignTokens.Palette.cream) // Soft beige for headers/footers
    }

    var tertiaryBackground: Color {
        return Color(hex: "#F8F9FA")
    }
    
    var accent: Color {
        return Color(hex: DesignTokens.Palette.charcoal) // Dark grey for buttons/tags
    }
    
    var secondaryAccent: Color {
        return Color(hex: DesignTokens.Palette.cream) // Soft beige for button text
    }
    
    var primary: Color {
        return Color(hex: DesignTokens.Palette.ink) // Pure black for static text
    }
    
    var secondary: Color {
        return Color(hex: "#444444") // Dark grey for secondary text
    }

    var tertiary: Color {
        return Color(red: 33, green: 37, blue: 41, opacity: 50%)
    }
    
    var link: Color {
        return Color(hex: "#2C2C2C") // Very dark grey for links
    }
    
    var hoveredLink: Color {
        return Color(hex: "#404040") // Slightly lighter dark grey on hover
    }
    
    var linkDecoration: TextDecoration = .underline
    
    var syntaxHighlighterTheme: HighlighterTheme = .xcodeLight
    
    // Additional colors for consistency with dark theme
    var cardBackground: Color {
        return Color(hex: DesignTokens.Palette.paper) // Card backgrounds
    }
    
    var border: Color {
        return Color(hex: "#D0D0D0") // Border colors
    }
    
    var mutedText: Color {
        return Color(hex: "#666666") // Muted text color
    }
    
    var success: Color {
        return Color(hex: "#28A745") // Success green
    }
    
    var warning: Color {
        return Color(hex: "#FFC107") // Warning yellow
    }
    
    var error: Color {
        return Color(hex: "#DC3545") // Error red
    }
}
