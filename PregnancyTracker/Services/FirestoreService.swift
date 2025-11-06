import Foundation
import FirebaseFirestore

class FirestoreService {
    private let db = Firestore.firestore()

    // MARK: - User Operations
    func saveUser(_ user: User) async throws {
        guard let userId = user.id else {
            throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "User ID is nil"])
        }
        try db.collection("users").document(userId).setData(from: user)
    }

    func fetchUser(userId: String) async throws -> User {
        let document = try await db.collection("users").document(userId).getDocument()
        return try document.data(as: User.self)
    }

    func updateUser(_ user: User) async throws {
        guard let userId = user.id else {
            throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "User ID is nil"])
        }
        var updatedUser = user
        updatedUser.updatedAt = Date()
        try db.collection("users").document(userId).setData(from: updatedUser, merge: true)
    }

    // MARK: - Pregnancy Operations
    func savePregnancy(_ pregnancy: Pregnancy) async throws -> String {
        let docRef = try db.collection("pregnancies").addDocument(from: pregnancy)
        return docRef.documentID
    }

    func fetchActivePregnancy(userId: String) async throws -> Pregnancy? {
        let snapshot = try await db.collection("pregnancies")
            .whereField("userId", isEqualTo: userId)
            .whereField("isActive", isEqualTo: true)
            .order(by: "createdAt", descending: true)
            .limit(to: 1)
            .getDocuments()

        return try snapshot.documents.first?.data(as: Pregnancy.self)
    }

    func updatePregnancy(_ pregnancy: Pregnancy) async throws {
        guard let pregnancyId = pregnancy.id else {
            throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Pregnancy ID is nil"])
        }
        var updatedPregnancy = pregnancy
        updatedPregnancy.updatedAt = Date()
        try db.collection("pregnancies").document(pregnancyId).setData(from: updatedPregnancy, merge: true)
    }

    // MARK: - Mood Entry Operations
    func saveMoodEntry(_ mood: MoodEntry) async throws -> String {
        let docRef = try db.collection("moodEntries").addDocument(from: mood)
        return docRef.documentID
    }

    func fetchMoodEntries(pregnancyId: String, limit: Int = 30) async throws -> [MoodEntry] {
        let snapshot = try await db.collection("moodEntries")
            .whereField("pregnancyId", isEqualTo: pregnancyId)
            .order(by: "date", descending: true)
            .limit(to: limit)
            .getDocuments()

        return try snapshot.documents.compactMap { try $0.data(as: MoodEntry.self) }
    }

    // MARK: - Child Prediction Operations
    func saveChildPrediction(_ prediction: ChildPrediction) async throws -> String {
        let docRef = try db.collection("childPredictions").addDocument(from: prediction)
        return docRef.documentID
    }

    func fetchChildPrediction(pregnancyId: String) async throws -> ChildPrediction? {
        let snapshot = try await db.collection("childPredictions")
            .whereField("pregnancyId", isEqualTo: pregnancyId)
            .order(by: "createdAt", descending: true)
            .limit(to: 1)
            .getDocuments()

        return try snapshot.documents.first?.data(as: ChildPrediction.self)
    }

    func updateChildPrediction(_ prediction: ChildPrediction) async throws {
        guard let predictionId = prediction.id else {
            throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Prediction ID is nil"])
        }
        try db.collection("childPredictions").document(predictionId).setData(from: prediction, merge: true)
    }
}
