import SwiftUI

struct Theme {
    // MARK: - Colors (Calm and Soft Palette)
    struct Colors {
        // Primary soft pastels
        static let primaryPink = Color(red: 0.98, green: 0.87, blue: 0.89) // Soft blush pink
        static let secondaryLavender = Color(red: 0.89, green: 0.85, blue: 0.95) // Gentle lavender
        static let accentPeach = Color(red: 1.0, green: 0.92, blue: 0.86) // Warm peach
        static let softMint = Color(red: 0.88, green: 0.97, blue: 0.93) // Calming mint

        // Neutrals
        static let background = Color(red: 0.99, green: 0.98, blue: 0.97) // Warm white
        static let cardBackground = Color.white
        static let secondaryBackground = Color(red: 0.97, green: 0.96, blue: 0.95) // Very light gray

        // Text colors
        static let textPrimary = Color(red: 0.3, green: 0.25, blue: 0.28) // Soft dark purple-gray
        static let textSecondary = Color(red: 0.6, green: 0.55, blue: 0.58) // Medium gray
        static let textTertiary = Color(red: 0.75, green: 0.72, blue: 0.74) // Light gray

        // Accent colors for moods
        static let joyfulGreen = Color(red: 0.67, green: 0.89, blue: 0.78)
        static let calmBlue = Color(red: 0.73, green: 0.87, blue: 0.95)
        static let anxiousOrange = Color(red: 1.0, green: 0.84, blue: 0.70)
        static let tiredPurple = Color(red: 0.82, green: 0.77, blue: 0.91)

        // Semantic colors
        static let success = Color(red: 0.67, green: 0.89, blue: 0.78)
        static let warning = Color(red: 1.0, green: 0.84, blue: 0.70)
        static let error = Color(red: 0.98, green: 0.74, blue: 0.76)
        static let info = Color(red: 0.73, green: 0.87, blue: 0.95)
    }

    // MARK: - Typography
    struct Fonts {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 28, weight: .semibold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .medium, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption = Font.system(size: 12, weight: .regular, design: .rounded)
    }

    // MARK: - Spacing
    struct Spacing {
        static let tiny: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 32
        static let huge: CGFloat = 48
    }

    // MARK: - Corner Radius
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 24
        static let circular: CGFloat = 999
    }

    // MARK: - Shadows
    struct Shadow {
        static let soft = Color.black.opacity(0.05)
        static let medium = Color.black.opacity(0.1)
        static let strong = Color.black.opacity(0.15)
    }
}

// MARK: - View Extensions for Easy Theme Application
extension View {
    func cardStyle() -> some View {
        self
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.large)
            .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 2)
    }

    func primaryButtonStyle() -> some View {
        self
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.textPrimary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(Theme.CornerRadius.medium)
            .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }

    func secondaryButtonStyle() -> some View {
        self
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.textPrimary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Theme.Colors.secondaryBackground)
            .cornerRadius(Theme.CornerRadius.medium)
    }

    func textFieldStyle() -> some View {
        self
            .font(Theme.Fonts.body)
            .padding()
            .background(Theme.Colors.secondaryBackground)
            .cornerRadius(Theme.CornerRadius.medium)
    }
}
