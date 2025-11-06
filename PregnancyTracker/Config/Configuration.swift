import Foundation

struct Configuration {
    // Gemini API Configuration
    static var geminiAPIKey: String {
        // In production, this should be stored securely
        // You can also use a .plist file or environment variables
        return ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    }

    // Firebase Configuration
    // Firebase is configured via GoogleService-Info.plist

    // App Configuration
    static let pregnancyDurationWeeks = 40
    static let daysPerWeek = 7
    static let totalPregnancyDays = pregnancyDurationWeeks * daysPerWeek
}
