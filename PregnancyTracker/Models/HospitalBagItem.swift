import Foundation
import FirebaseFirestore

struct HospitalBagItem: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var name: String
    var category: ItemCategory
    var isPacked: Bool
    var quantity: Int
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    enum ItemCategory: String, Codable, CaseIterable {
        case forMom = "For Mom"
        case forBaby = "For Baby"
        case forPartner = "For Partner"
        case documents = "Documents"
        case entertainment = "Entertainment"
        case toiletries = "Toiletries"
        case other = "Other"

        var icon: String {
            switch self {
            case .forMom: return "figure.stand.dress"
            case .forBaby: return "baby.bottle.fill"
            case .forPartner: return "person.fill"
            case .documents: return "doc.text.fill"
            case .entertainment: return "book.fill"
            case .toiletries: return "basket.fill"
            case .other: return "bag.fill"
            }
        }
    }

    init(
        id: String? = nil,
        userId: String,
        name: String,
        category: ItemCategory,
        isPacked: Bool = false,
        quantity: Int = 1,
        notes: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.category = category
        self.isPacked = isPacked
        self.quantity = quantity
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// Predefined checklist items
extension HospitalBagItem {
    static func defaultItems(userId: String) -> [HospitalBagItem] {
        return [
            // For Mom
            HospitalBagItem(userId: userId, name: "Comfortable nightgowns (2-3)", category: .forMom),
            HospitalBagItem(userId: userId, name: "Nursing bras (2)", category: .forMom),
            HospitalBagItem(userId: userId, name: "Maternity pads", category: .forMom),
            HospitalBagItem(userId: userId, name: "Comfortable slippers", category: .forMom),
            HospitalBagItem(userId: userId, name: "Going home outfit", category: .forMom),
            HospitalBagItem(userId: userId, name: "Breast pads", category: .forMom),
            HospitalBagItem(userId: userId, name: "Underwear (several pairs)", category: .forMom),
            HospitalBagItem(userId: userId, name: "Robe", category: .forMom),

            // For Baby
            HospitalBagItem(userId: userId, name: "Newborn outfits (2-3)", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Onesies (3-4)", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Sleepsuits", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Baby blanket", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Newborn diapers", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Baby wipes", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Going home outfit", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Baby hat and socks", category: .forBaby),
            HospitalBagItem(userId: userId, name: "Car seat (installed)", category: .forBaby),

            // For Partner
            HospitalBagItem(userId: userId, name: "Comfortable clothes", category: .forPartner),
            HospitalBagItem(userId: userId, name: "Snacks and drinks", category: .forPartner),
            HospitalBagItem(userId: userId, name: "Phone charger", category: .forPartner),
            HospitalBagItem(userId: userId, name: "Pillow", category: .forPartner),

            // Documents
            HospitalBagItem(userId: userId, name: "ID and insurance cards", category: .documents),
            HospitalBagItem(userId: userId, name: "Birth plan (if you have one)", category: .documents),
            HospitalBagItem(userId: userId, name: "Hospital registration forms", category: .documents),
            HospitalBagItem(userId: userId, name: "Pediatrician contact info", category: .documents),

            // Toiletries
            HospitalBagItem(userId: userId, name: "Toothbrush and toothpaste", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Shampoo and conditioner", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Body wash", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Face wash", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Deodorant", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Hair ties", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Lip balm", category: .toiletries),
            HospitalBagItem(userId: userId, name: "Glasses/contacts (if needed)", category: .toiletries),

            // Entertainment
            HospitalBagItem(userId: userId, name: "Phone and charger", category: .entertainment),
            HospitalBagItem(userId: userId, name: "Camera", category: .entertainment),
            HospitalBagItem(userId: userId, name: "Books or magazines", category: .entertainment),
            HospitalBagItem(userId: userId, name: "Music player", category: .entertainment),
        ]
    }
}
