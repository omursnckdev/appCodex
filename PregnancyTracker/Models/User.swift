import Foundation
import FirebaseFirestore

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    var email: String
    var name: String
    var profileImageURL: String?
    var partnerName: String?
    var partnerImageURL: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String? = nil,
        email: String,
        name: String,
        profileImageURL: String? = nil,
        partnerName: String? = nil,
        partnerImageURL: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.profileImageURL = profileImageURL
        self.partnerName = partnerName
        self.partnerImageURL = partnerImageURL
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
