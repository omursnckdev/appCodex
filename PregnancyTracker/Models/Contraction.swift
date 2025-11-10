import Foundation
import FirebaseFirestore

struct Contraction: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval?
    var createdAt: Date

    init(
        id: String? = nil,
        userId: String,
        startTime: Date = Date(),
        endTime: Date? = nil,
        duration: TimeInterval? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.createdAt = createdAt
    }

    var durationString: String {
        guard let duration = duration else { return "In progress..." }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct ContractionSession: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var contractions: [Contraction]
    var startTime: Date
    var endTime: Date?
    var createdAt: Date

    init(
        id: String? = nil,
        userId: String,
        contractions: [Contraction] = [],
        startTime: Date = Date(),
        endTime: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.contractions = contractions
        self.startTime = startTime
        self.endTime = endTime
        self.createdAt = createdAt
    }

    var averageFrequency: TimeInterval? {
        guard contractions.count > 1 else { return nil }

        var totalInterval: TimeInterval = 0
        for i in 0..<(contractions.count - 1) {
            let interval = contractions[i + 1].startTime.timeIntervalSince(contractions[i].startTime)
            totalInterval += interval
        }

        return totalInterval / Double(contractions.count - 1)
    }

    var averageDuration: TimeInterval? {
        let durations = contractions.compactMap { $0.duration }
        guard !durations.isEmpty else { return nil }

        let total = durations.reduce(0, +)
        return total / Double(durations.count)
    }

    var shouldGoToHospital: Bool {
        // Rule: 5-1-1 (contractions every 5 minutes, lasting 1 minute, for 1 hour)
        guard let avgFrequency = averageFrequency,
              let avgDuration = averageDuration,
              contractions.count >= 12 else {
            return false
        }

        let frequencyInMinutes = avgFrequency / 60
        let durationInSeconds = avgDuration

        // Check if contractions are 5 minutes apart and lasting 1 minute
        return frequencyInMinutes <= 5 && durationInSeconds >= 60
    }
}
