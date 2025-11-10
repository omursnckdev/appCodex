import SwiftUI

struct Theme {
    // MARK: - Colors (Adaptive for Light and Dark Mode)
    struct Colors {
        // Primary soft pastels (adaptive)
        static let primaryPink = Color("PrimaryPink", bundle: nil)
            .fallback(
                light: Color(red: 0.98, green: 0.87, blue: 0.89),
                dark: Color(red: 0.85, green: 0.65, blue: 0.70)
            )

        static let secondaryLavender = Color("SecondaryLavender", bundle: nil)
            .fallback(
                light: Color(red: 0.89, green: 0.85, blue: 0.95),
                dark: Color(red: 0.65, green: 0.60, blue: 0.75)
            )

        static let accentPeach = Color("AccentPeach", bundle: nil)
            .fallback(
                light: Color(red: 1.0, green: 0.92, blue: 0.86),
                dark: Color(red: 0.85, green: 0.75, blue: 0.65)
            )

        static let softMint = Color("SoftMint", bundle: nil)
            .fallback(
                light: Color(red: 0.88, green: 0.97, blue: 0.93),
                dark: Color(red: 0.55, green: 0.75, blue: 0.68)
            )

        // Neutrals (adaptive)
        static let background = Color("Background", bundle: nil)
            .fallback(
                light: Color(red: 0.99, green: 0.98, blue: 0.97),
                dark: Color(red: 0.1, green: 0.1, blue: 0.12)
            )

        static let cardBackground = Color("CardBackground", bundle: nil)
            .fallback(
                light: Color.white,
                dark: Color(red: 0.15, green: 0.15, blue: 0.18)
            )

        static let secondaryBackground = Color("SecondaryBackground", bundle: nil)
            .fallback(
                light: Color(red: 0.97, green: 0.96, blue: 0.95),
                dark: Color(red: 0.2, green: 0.2, blue: 0.23)
            )

        // Text colors (adaptive)
        static let textPrimary = Color("TextPrimary", bundle: nil)
            .fallback(
                light: Color(red: 0.3, green: 0.25, blue: 0.28),
                dark: Color(red: 0.95, green: 0.95, blue: 0.97)
            )

        static let textSecondary = Color("TextSecondary", bundle: nil)
            .fallback(
                light: Color(red: 0.6, green: 0.55, blue: 0.58),
                dark: Color(red: 0.7, green: 0.68, blue: 0.72)
            )

        static let textTertiary = Color("TextTertiary", bundle: nil)
            .fallback(
                light: Color(red: 0.75, green: 0.72, blue: 0.74),
                dark: Color(red: 0.5, green: 0.48, blue: 0.52)
            )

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

// MARK: - Color Extensions for Dark Mode Support

extension Color {
    func fallback(light: Color, dark: Color) -> Color {
        // This returns the color itself, but SwiftUI will automatically adapt based on color scheme
        // The named colors from asset catalog will be used if available
        return Color(light: light, dark: dark)
    }

    init(light: Color, dark: Color) {
        self.init(UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(dark)
            default:
                return UIColor(light)
            }
        })
    }
}

// MARK: - Theme Manager for Dynamic Theme Switching

class ThemeManager: ObservableObject {
    @Published var colorScheme: ColorScheme?

    static let shared = ThemeManager()

    private init() {
        // Load saved preference
        if let savedScheme = UserDefaults.standard.string(forKey: "colorScheme") {
            switch savedScheme {
            case "dark":
                colorScheme = .dark
            case "light":
                colorScheme = .light
            default:
                colorScheme = nil
            }
        }
    }

    func setColorScheme(_ scheme: ColorScheme?) {
        colorScheme = scheme

        // Save preference
        if let scheme = scheme {
            UserDefaults.standard.set(scheme == .dark ? "dark" : "light", forKey: "colorScheme")
        } else {
            UserDefaults.standard.removeObject(forKey: "colorScheme")
        }
    }
}
