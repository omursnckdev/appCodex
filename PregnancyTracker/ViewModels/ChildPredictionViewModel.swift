import Foundation
import UIKit
import Combine

@MainActor
class ChildPredictionViewModel: ObservableObject {
    @Published var childPrediction: ChildPrediction?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var uploadProgress: Double = 0

    private let firestoreService = FirestoreService()
    private let storageService = FirebaseStorageService()
    private let geminiService = GeminiService()

    func loadPrediction(pregnancyId: String) async {
        isLoading = true
        errorMessage = nil

        do {
            childPrediction = try await firestoreService.fetchChildPrediction(pregnancyId: pregnancyId)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func createPrediction(
        userId: String,
        pregnancyId: String,
        motherImage: UIImage,
        fatherImage: UIImage
    ) async {
        isLoading = true
        errorMessage = nil
        uploadProgress = 0

        do {
            // Upload mother's image
            uploadProgress = 0.2
            let motherImageURL = try await storageService.uploadImage(motherImage, type: .profile, userId: userId)

            // Upload father's image
            uploadProgress = 0.4
            let fatherImageURL = try await storageService.uploadImage(fatherImage, type: .partner, userId: userId)

            // Generate descriptions for each age
            uploadProgress = 0.6
            var predictions: [ChildPrediction.AgePrediction] = []

            for age in ChildPrediction.AgePrediction.Age.allCases {
                let description = try await geminiService.generateChildPredictionDescription(age: age)
                predictions.append(ChildPrediction.AgePrediction(
                    age: age,
                    imageURL: nil, // In production, this would call an image generation API
                    description: description
                ))
            }

            uploadProgress = 0.8

            // Save prediction to Firestore
            var prediction = ChildPrediction(
                userId: userId,
                pregnancyId: pregnancyId,
                motherImageURL: motherImageURL,
                fatherImageURL: fatherImageURL,
                predictions: predictions,
                status: .completed
            )

            let predictionId = try await firestoreService.saveChildPrediction(prediction)
            prediction.id = predictionId

            childPrediction = prediction
            uploadProgress = 1.0
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            uploadProgress = 0
        }
    }

    // Note: In a production app, you would integrate with an actual image generation API
    // such as Stable Diffusion, Midjourney API, or a specialized face morphing service
    // to generate realistic child predictions based on parent photos
}
