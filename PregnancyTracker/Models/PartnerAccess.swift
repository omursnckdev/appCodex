import Foundation
import FirebaseFirestore

struct PartnerAccess: Codable, Identifiable {
    @DocumentID var id: String?
    var pregnancyId: String
    var primaryUserId: String
    var partnerUserId: String?
    var partnerEmail: String?
    var accessCode: String
    var status: AccessStatus
    var permissions: PartnerPermissions
    var createdAt: Date
    var acceptedAt: Date?

    enum AccessStatus: String, Codable {
        case pending = "Pending"
        case active = "Active"
        case revoked = "Revoked"
    }

    struct PartnerPermissions: Codable {
        var canViewBabyDevelopment: Bool
        var canViewMoodTracker: Bool
        var canAddMoodEntries: Bool
        var canViewChildPrediction: Bool
        var canViewContractionTimer: Bool
        var canEditContractionTimer: Bool
        var canViewHospitalBag: Bool
        var canEditHospitalBag: Bool
        var canViewProfile: Bool

        static var `default`: PartnerPermissions {
            PartnerPermissions(
                canViewBabyDevelopment: true,
                canViewMoodTracker: true,
                canAddMoodEntries: true,
                canViewChildPrediction: true,
                canViewContractionTimer: true,
                canEditContractionTimer: true,
                canViewHospitalBag: true,
                canEditHospitalBag: true,
                canViewProfile: true
            )
        }
    }

    init(
        id: String? = nil,
        pregnancyId: String,
        primaryUserId: String,
        partnerUserId: String? = nil,
        partnerEmail: String? = nil,
        accessCode: String = PartnerAccess.generateAccessCode(),
        status: AccessStatus = .pending,
        permissions: PartnerPermissions = .default,
        createdAt: Date = Date(),
        acceptedAt: Date? = nil
    ) {
        self.id = id
        self.pregnancyId = pregnancyId
        self.primaryUserId = primaryUserId
        self.partnerUserId = partnerUserId
        self.partnerEmail = partnerEmail
        self.accessCode = accessCode
        self.status = status
        self.permissions = permissions
        self.createdAt = createdAt
        self.acceptedAt = acceptedAt
    }

    static func generateAccessCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map{ _ in letters.randomElement()! })
    }
}

struct PartnerUpdate: Codable, Identifiable {
    @DocumentID var id: String?
    var pregnancyId: String
    var userId: String
    var userName: String
    var updateType: UpdateType
    var message: String?
    var createdAt: Date

    enum UpdateType: String, Codable {
        case moodEntry = "Mood Entry"
        case contractionStarted = "Contraction Started"
        case hospitalBagUpdate = "Hospital Bag Update"
        case generalNote = "General Note"
    }

    init(
        id: String? = nil,
        pregnancyId: String,
        userId: String,
        userName: String,
        updateType: UpdateType,
        message: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.pregnancyId = pregnancyId
        self.userId = userId
        self.userName = userName
        self.updateType = updateType
        self.message = message
        self.createdAt = createdAt
    }
}
