import Foundation
import FirebaseFirestore

struct MoodEntry: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var pregnancyId: String
    var date: Date
    var mood: Mood
    var notes: String?
    var symptoms: [String]
    var energyLevel: Int // 1-5
    var aiResponse: String? // AI-generated supportive message

    enum Mood: String, Codable, CaseIterable {
        case joyful = "Joyful"
        case excited = "Excited"
        case calm = "Calm"
        case anxious = "Anxious"
        case tired = "Tired"
        case emotional = "Emotional"
        case uncomfortable = "Uncomfortable"
        case worried = "Worried"

        var emoji: String {
            switch self {
            case .joyful: return "😊"
            case .excited: return "🤗"
            case .calm: return "😌"
            case .anxious: return "😰"
            case .tired: return "😴"
            case .emotional: return "🥺"
            case .uncomfortable: return "😣"
            case .worried: return "😟"
            }
        }

        var color: String {
            switch self {
            case .joyful, .excited: return "green"
            case .calm: return "blue"
            case .anxious, .worried: return "orange"
            case .tired, .uncomfortable: return "purple"
            case .emotional: return "pink"
            }
        }
    }

    init(
        id: String? = nil,
        userId: String,
        pregnancyId: String,
        date: Date = Date(),
        mood: Mood,
        notes: String? = nil,
        symptoms: [String] = [],
        energyLevel: Int = 3,
        aiResponse: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.pregnancyId = pregnancyId
        self.date = date
        self.mood = mood
        self.notes = notes
        self.symptoms = symptoms
        self.energyLevel = energyLevel
        self.aiResponse = aiResponse
    }
}
