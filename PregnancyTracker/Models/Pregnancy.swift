import Foundation
import FirebaseFirestore

struct Pregnancy: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var dueDate: Date
    var startDate: Date
    var babyName: String?
    var babyGender: BabyGender?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    enum BabyGender: String, Codable, CaseIterable {
        case boy = "Boy"
        case girl = "Girl"
        case surprise = "Surprise"
    }

    init(
        id: String? = nil,
        userId: String,
        dueDate: Date,
        startDate: Date? = nil,
        babyName: String? = nil,
        babyGender: BabyGender? = nil,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.dueDate = dueDate
        // Calculate start date (40 weeks before due date)
        self.startDate = startDate ?? Calendar.current.date(byAdding: .day, value: -280, to: dueDate) ?? dueDate
        self.babyName = babyName
        self.babyGender = babyGender
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    // Calculate current week and day
    var currentWeek: Int {
        let daysSinceStart = Calendar.current.dateComponents([.day], from: startDate, to: Date()).day ?? 0
        return min(daysSinceStart / 7 + 1, 40)
    }

    var currentDay: Int {
        let daysSinceStart = Calendar.current.dateComponents([.day], from: startDate, to: Date()).day ?? 0
        return min(daysSinceStart + 1, 280)
    }

    var daysRemaining: Int {
        let daysUntilDue = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
        return max(daysUntilDue, 0)
    }

    var weeksRemaining: Int {
        return daysRemaining / 7
    }

    var progressPercentage: Double {
        let totalDays = 280.0
        let daysPassed = Double(currentDay)
        return min(daysPassed / totalDays, 1.0)
    }
}
