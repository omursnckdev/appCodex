import Foundation
import HealthKit

class HealthKitService: ObservableObject {
    @Published var isAuthorized = false
    @Published var errorMessage: String?

    private let healthStore = HKHealthStore()

    static let shared = HealthKitService()

    // Health data types we want to read/write
    private let readTypes: Set<HKSampleType> = [
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .restingHeartRate)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
        HKObjectType.quantityType(forIdentifier: .height)!,
        HKObjectType.quantityType(forIdentifier: .bodyMassIndex)!,
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
    ]

    private let writeTypes: Set<HKSampleType> = [
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
    ]

    private init() {
        checkAuthorizationStatus()
    }

    // MARK: - Authorization

    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }

        do {
            try await healthStore.requestAuthorization(toShare: writeTypes, read: readTypes)
            await MainActor.run {
                isAuthorized = true
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to authorize HealthKit: \(error.localizedDescription)"
            }
            throw error
        }
    }

    func checkAuthorizationStatus() {
        guard HKHealthStore.isHealthDataAvailable() else {
            isAuthorized = false
            return
        }

        // Check if we have authorization for at least one type
        if let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) {
            let status = healthStore.authorizationStatus(for: heartRateType)
            isAuthorized = (status == .sharingAuthorized)
        }
    }

    // MARK: - Read Health Data

    func getLatestWeight() async throws -> Double? {
        guard let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass) else {
            return nil
        }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: weightType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            let weight = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
            print("Latest weight: \(weight) kg")
        }

        return try await withCheckedThrowingContinuation { continuation in
            var result: Double?

            let query = HKSampleQuery(
                sampleType: weightType,
                predicate: nil,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                if let sample = samples?.first as? HKQuantitySample {
                    result = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                }

                continuation.resume(returning: result)
            }

            healthStore.execute(query)
        }
    }

    func getHeartRate(from startDate: Date, to endDate: Date) async throws -> [HeartRateData] {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            return []
        }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: heartRateType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                let heartRateData = (samples as? [HKQuantitySample])?.map { sample in
                    HeartRateData(
                        value: sample.quantity.doubleValue(for: HKUnit(from: "count/min")),
                        date: sample.endDate
                    )
                } ?? []

                continuation.resume(returning: heartRateData)
            }

            healthStore.execute(query)
        }
    }

    func getStepCount(for date: Date) async throws -> Double {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return 0
        }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                let sum = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: sum)
            }

            healthStore.execute(query)
        }
    }

    func getSleepAnalysis(from startDate: Date, to endDate: Date) async throws -> [SleepData] {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            return []
        }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                let sleepData = (samples as? [HKCategorySample])?.map { sample in
                    SleepData(
                        startDate: sample.startDate,
                        endDate: sample.endDate,
                        value: sample.value
                    )
                } ?? []

                continuation.resume(returning: sleepData)
            }

            healthStore.execute(query)
        }
    }

    // MARK: - Write Health Data

    func saveWeight(_ weight: Double, date: Date = Date()) async throws {
        guard let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass) else {
            throw HealthKitError.typeNotAvailable
        }

        let weightQuantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: weight)
        let weightSample = HKQuantitySample(type: weightType, quantity: weightQuantity, start: date, end: date)

        try await healthStore.save(weightSample)
    }

    // MARK: - Helper Methods

    func getWeeklyAverageHeartRate() async throws -> Double? {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate)!

        let heartRateData = try await getHeartRate(from: startDate, to: endDate)

        guard !heartRateData.isEmpty else { return nil }

        let sum = heartRateData.reduce(0.0) { $0 + $1.value }
        return sum / Double(heartRateData.count)
    }

    func getWeeklyStepCount() async throws -> Double {
        var totalSteps = 0.0

        for i in 0..<7 {
            let date = Calendar.current.date(byAdding: .day, value: -i, to: Date())!
            let steps = try await getStepCount(for: date)
            totalSteps += steps
        }

        return totalSteps
    }
}

// MARK: - Data Models

struct HeartRateData: Identifiable {
    let id = UUID()
    let value: Double
    let date: Date
}

struct SleepData: Identifiable {
    let id = UUID()
    let startDate: Date
    let endDate: Date
    let value: Int

    var duration: TimeInterval {
        endDate.timeIntervalSince(startDate)
    }

    var durationInHours: Double {
        duration / 3600
    }
}

// MARK: - Errors

enum HealthKitError: Error {
    case notAvailable
    case typeNotAvailable
    case authorizationDenied

    var localizedDescription: String {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .typeNotAvailable:
            return "The requested health data type is not available"
        case .authorizationDenied:
            return "HealthKit authorization was denied"
        }
    }
}
