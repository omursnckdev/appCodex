import Foundation
import Combine

@MainActor
class MoodViewModel: ObservableObject {
    @Published var moodEntries: [MoodEntry] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var aiSupportMessage: String?

    private let firestoreService = FirestoreService()
    private let geminiService = GeminiService()

    func loadMoodEntries(pregnancyId: String) async {
        isLoading = true
        errorMessage = nil

        do {
            moodEntries = try await firestoreService.fetchMoodEntries(pregnancyId: pregnancyId)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func saveMoodEntry(
        userId: String,
        pregnancyId: String,
        mood: MoodEntry.Mood,
        notes: String?,
        symptoms: [String],
        energyLevel: Int,
        currentWeek: Int
    ) async {
        isLoading = true
        errorMessage = nil

        do {
            // Generate AI support message
            let aiResponse = try await geminiService.generateMoodSupport(
                mood: mood,
                notes: notes,
                week: currentWeek,
                symptoms: symptoms
            )

            var moodEntry = MoodEntry(
                userId: userId,
                pregnancyId: pregnancyId,
                mood: mood,
                notes: notes,
                symptoms: symptoms,
                energyLevel: energyLevel,
                aiResponse: aiResponse
            )

            let entryId = try await firestoreService.saveMoodEntry(moodEntry)
            moodEntry.id = entryId

            moodEntries.insert(moodEntry, at: 0)
            aiSupportMessage = aiResponse
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func getMoodTrend() -> [MoodEntry.Mood: Int] {
        var trend: [MoodEntry.Mood: Int] = [:]
        for entry in moodEntries {
            trend[entry.mood, default: 0] += 1
        }
        return trend
    }

    func getAverageEnergyLevel() -> Double {
        guard !moodEntries.isEmpty else { return 0 }
        let sum = moodEntries.reduce(0) { $0 + $1.energyLevel }
        return Double(sum) / Double(moodEntries.count)
    }
}
