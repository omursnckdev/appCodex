import Foundation
import GoogleGenerativeAI

class GeminiService {
    private let model: GenerativeModel
    private let chat: Chat

    init() {
        let apiKey = Configuration.geminiAPIKey
        model = GenerativeModel(name: "gemini-1.5-pro", apiKey: apiKey)
        chat = model.startChat()
    }

    // MARK: - Mood Support
    func generateMoodSupport(
        mood: MoodEntry.Mood,
        notes: String?,
        week: Int,
        symptoms: [String]
    ) async throws -> String {
        let prompt = """
        You are a compassionate and knowledgeable pregnancy support assistant. A mother who is \(week) weeks pregnant is feeling \(mood.rawValue.lowercased()).

        Additional context:
        \(notes.map { "Notes: \($0)" } ?? "")
        \(symptoms.isEmpty ? "" : "Symptoms: \(symptoms.joined(separator: ", "))")

        Please provide:
        1. Empathetic acknowledgment of their feelings
        2. Brief explanation of why they might be feeling this way (if pregnancy-related)
        3. 2-3 practical, specific tips to help them feel better
        4. Encouragement and reassurance

        Keep the response warm, supportive, and concise (3-4 paragraphs). Use a calm, gentle tone.
        """

        let response = try await model.generateContent(prompt)
        guard let text = response.text else {
            throw NSError(domain: "GeminiService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No response from AI"])
        }

        return text
    }

    // MARK: - Child Prediction Description
    func generateChildPredictionDescription(age: ChildPrediction.AgePrediction.Age) async throws -> String {
        let prompt = """
        Generate a brief, warm, and exciting description for an AI-generated image of what a child might look like at \(age.displayName).
        Keep it under 50 words. Focus on the joy and wonder of seeing their future child.
        """

        let response = try await model.generateContent(prompt)
        guard let text = response.text else {
            throw NSError(domain: "GeminiService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No response from AI"])
        }

        return text
    }

    // MARK: - Personalized Daily Tips
    func generatePersonalizedTip(
        week: Int,
        recentMoods: [MoodEntry.Mood],
        symptoms: [String]
    ) async throws -> String {
        let moodSummary = recentMoods.isEmpty ? "various moods" : recentMoods.map { $0.rawValue }.joined(separator: ", ")

        let prompt = """
        You are a pregnancy wellness advisor. Provide one personalized, actionable tip for a mother who is \(week) weeks pregnant.

        Recent emotional state: \(moodSummary)
        \(symptoms.isEmpty ? "" : "Recent symptoms: \(symptoms.joined(separator: ", "))")

        The tip should be:
        - Specific and immediately actionable
        - Relevant to their current week and emotional state
        - Positive and encouraging
        - Under 50 words

        Start with "Today's tip:" and then provide the tip.
        """

        let response = try await model.generateContent(prompt)
        guard let text = response.text else {
            throw NSError(domain: "GeminiService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No response from AI"])
        }

        return text
    }

    // MARK: - Interactive Chat for Questions
    func askQuestion(_ question: String, week: Int) async throws -> String {
        let contextPrompt = """
        You are a knowledgeable pregnancy support assistant. The user is \(week) weeks pregnant and has a question.
        Provide accurate, helpful information while being warm and supportive. If it's a medical concern, advise them to consult their healthcare provider.

        Question: \(question)
        """

        let response = try await model.generateContent(contextPrompt)
        guard let text = response.text else {
            throw NSError(domain: "GeminiService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No response from AI"])
        }

        return text
    }

    // MARK: - Weekly Summary
    func generateWeeklySummary(
        week: Int,
        moodEntries: [MoodEntry],
        dailyInfo: DailyInfo
    ) async throws -> String {
        let moodSummary = moodEntries.map { "\($0.mood.rawValue): \($0.notes ?? "No notes")" }.joined(separator: "\n")

        let prompt = """
        Create a warm, encouraging weekly summary for a mother who just completed week \(week) of pregnancy.

        This week's moods:
        \(moodSummary.isEmpty ? "No mood entries recorded" : moodSummary)

        Baby development this week: \(dailyInfo.babyDevelopment)

        Provide:
        1. Celebration of completing this week
        2. Highlight of baby's development
        3. Acknowledgment of emotional journey (if moods were recorded)
        4. Encouraging note for the week ahead

        Keep it under 150 words and make it heartfelt.
        """

        let response = try await model.generateContent(prompt)
        guard let text = response.text else {
            throw NSError(domain: "GeminiService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No response from AI"])
        }

        return text
    }

    // Note: For actual child face prediction, you would need to use a specialized image generation API
    // like Imagen or integrate with a face morphing service. This is a placeholder for that functionality.
    func generateChildImagePrompt(motherImageURL: String, fatherImageURL: String, age: ChildPrediction.AgePrediction.Age) -> String {
        return """
        Generate a realistic image of a child at \(age.displayName) by combining facial features from both parents.
        The image should be natural, age-appropriate, and show a happy, healthy child.
        Mother image reference: \(motherImageURL)
        Father image reference: \(fatherImageURL)
        """
    }
}
