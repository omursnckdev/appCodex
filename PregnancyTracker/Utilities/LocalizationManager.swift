import Foundation
import SwiftUI

class LocalizationManager: ObservableObject {
    @Published var currentLanguage: Language = .english

    static let shared = LocalizationManager()

    enum Language: String, CaseIterable {
        case english = "en"
        case spanish = "es"
        case french = "fr"
        case german = "de"
        case italian = "it"
        case portuguese = "pt"
        case chinese = "zh"
        case japanese = "ja"
        case korean = "ko"

        var displayName: String {
            switch self {
            case .english: return "English"
            case .spanish: return "Español"
            case .french: return "Français"
            case .german: return "Deutsch"
            case .italian: return "Italiano"
            case .portuguese: return "Português"
            case .chinese: return "中文"
            case .japanese: return "日本語"
            case .korean: return "한국어"
            }
        }

        var flag: String {
            switch self {
            case .english: return "🇺🇸"
            case .spanish: return "🇪🇸"
            case .french: return "🇫🇷"
            case .german: return "🇩🇪"
            case .italian: return "🇮🇹"
            case .portuguese: return "🇵🇹"
            case .chinese: return "🇨🇳"
            case .japanese: return "🇯🇵"
            case .korean: return "🇰🇷"
            }
        }
    }

    private init() {
        // Load saved language preference
        if let savedLanguageCode = UserDefaults.standard.string(forKey: "preferredLanguage"),
           let savedLanguage = Language(rawValue: savedLanguageCode) {
            currentLanguage = savedLanguage
        } else {
            // Use system language if available
            if let systemLanguageCode = Locale.current.language.languageCode?.identifier,
               let systemLanguage = Language(rawValue: systemLanguageCode) {
                currentLanguage = systemLanguage
            }
        }
    }

    func setLanguage(_ language: Language) {
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: "preferredLanguage")
    }

    func localized(_ key: String) -> String {
        // In a real app, you would load from localized string files
        // For now, we'll use a simple dictionary
        return translations[currentLanguage]?[key] ?? key
    }

    // MARK: - Translations Dictionary

    private let translations: [Language: [String: String]] = [
        .english: [
            "home": "Home",
            "baby": "Baby",
            "mood": "Mood",
            "future": "Future",
            "profile": "Profile",
            "contraction_timer": "Contraction Timer",
            "hospital_bag": "Hospital Bag",
            "week": "Week",
            "day": "Day",
            "days_remaining": "Days Remaining",
            "due_date": "Due Date",
            "pregnancy_progress": "Pregnancy Progress",
            "mood_tracker": "Mood Tracker",
            "how_are_you_feeling": "How are you feeling?",
            "add_mood": "Add Mood",
            "contractions": "Contractions",
            "start_timing": "Start Timing",
            "hospital_bag_checklist": "Hospital Bag Checklist",
            "items_packed": "items packed",
            "settings": "Settings",
            "language": "Language",
            "dark_mode": "Dark Mode",
            "notifications": "Notifications",
            "partner_access": "Partner Access",
            "export_journal": "Export Journal",
            "health_integration": "Health Integration"
        ],
        .spanish: [
            "home": "Inicio",
            "baby": "Bebé",
            "mood": "Estado de Ánimo",
            "future": "Futuro",
            "profile": "Perfil",
            "contraction_timer": "Temporizador de Contracciones",
            "hospital_bag": "Bolsa de Hospital",
            "week": "Semana",
            "day": "Día",
            "days_remaining": "Días Restantes",
            "due_date": "Fecha de Parto",
            "pregnancy_progress": "Progreso del Embarazo",
            "mood_tracker": "Rastreador de Estado de Ánimo",
            "how_are_you_feeling": "¿Cómo te sientes?",
            "add_mood": "Agregar Estado de Ánimo",
            "contractions": "Contracciones",
            "start_timing": "Iniciar Cronometraje",
            "hospital_bag_checklist": "Lista de Bolsa de Hospital",
            "items_packed": "artículos empacados",
            "settings": "Configuración",
            "language": "Idioma",
            "dark_mode": "Modo Oscuro",
            "notifications": "Notificaciones",
            "partner_access": "Acceso de Pareja",
            "export_journal": "Exportar Diario",
            "health_integration": "Integración de Salud"
        ],
        .french: [
            "home": "Accueil",
            "baby": "Bébé",
            "mood": "Humeur",
            "future": "Futur",
            "profile": "Profil",
            "contraction_timer": "Minuteur de Contractions",
            "hospital_bag": "Sac d'Hôpital",
            "week": "Semaine",
            "day": "Jour",
            "days_remaining": "Jours Restants",
            "due_date": "Date d'Accouchement",
            "pregnancy_progress": "Progression de la Grossesse",
            "mood_tracker": "Suivi d'Humeur",
            "how_are_you_feeling": "Comment vous sentez-vous?",
            "add_mood": "Ajouter Humeur",
            "contractions": "Contractions",
            "start_timing": "Commencer le Chronométrage",
            "hospital_bag_checklist": "Liste de Sac d'Hôpital",
            "items_packed": "articles emballés",
            "settings": "Paramètres",
            "language": "Langue",
            "dark_mode": "Mode Sombre",
            "notifications": "Notifications",
            "partner_access": "Accès Partenaire",
            "export_journal": "Exporter Journal",
            "health_integration": "Intégration Santé"
        ],
        .german: [
            "home": "Startseite",
            "baby": "Baby",
            "mood": "Stimmung",
            "future": "Zukunft",
            "profile": "Profil",
            "contraction_timer": "Wehen-Timer",
            "hospital_bag": "Kliniktasche",
            "week": "Woche",
            "day": "Tag",
            "days_remaining": "Verbleibende Tage",
            "due_date": "Geburtstermin",
            "pregnancy_progress": "Schwangerschaftsfortschritt",
            "mood_tracker": "Stimmungs-Tracker",
            "how_are_you_feeling": "Wie fühlst du dich?",
            "add_mood": "Stimmung Hinzufügen",
            "contractions": "Wehen",
            "start_timing": "Zeitmessung Starten",
            "hospital_bag_checklist": "Kliniktasche Checkliste",
            "items_packed": "Artikel gepackt",
            "settings": "Einstellungen",
            "language": "Sprache",
            "dark_mode": "Dunkler Modus",
            "notifications": "Benachrichtigungen",
            "partner_access": "Partner-Zugang",
            "export_journal": "Tagebuch Exportieren",
            "health_integration": "Gesundheitsintegration"
        ]
    ]
}

// MARK: - SwiftUI Extension

extension String {
    func localized() -> String {
        return LocalizationManager.shared.localized(self)
    }
}
