import Foundation
import FirebaseFirestore

struct ChildPrediction: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var pregnancyId: String
    var motherImageURL: String
    var fatherImageURL: String
    var predictions: [AgePrediction]
    var createdAt: Date
    var status: PredictionStatus

    enum PredictionStatus: String, Codable {
        case processing = "Processing"
        case completed = "Completed"
        case failed = "Failed"
    }

    struct AgePrediction: Codable, Identifiable {
        var id: String { age.rawValue }
        var age: Age
        var imageURL: String?
        var description: String

        enum Age: String, Codable, CaseIterable {
            case newborn = "Newborn"
            case oneYear = "1 Year"
            case fourYears = "4 Years"
            case twelveYears = "12 Years"
            case twentyYears = "20 Years"

            var displayName: String {
                return rawValue
            }
        }
    }

    init(
        id: String? = nil,
        userId: String,
        pregnancyId: String,
        motherImageURL: String,
        fatherImageURL: String,
        predictions: [AgePrediction] = [],
        createdAt: Date = Date(),
        status: PredictionStatus = .processing
    ) {
        self.id = id
        self.userId = userId
        self.pregnancyId = pregnancyId
        self.motherImageURL = motherImageURL
        self.fatherImageURL = fatherImageURL
        self.predictions = predictions
        self.createdAt = createdAt
        self.status = status
    }
}
