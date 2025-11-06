import Foundation
import Combine

@MainActor
class PregnancyViewModel: ObservableObject {
    @Published var currentPregnancy: Pregnancy?
    @Published var dailyInfo: DailyInfo?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firestoreService = FirestoreService()

    func loadActivePregnancy(userId: String) async {
        isLoading = true
        errorMessage = nil

        do {
            currentPregnancy = try await firestoreService.fetchActivePregnancy(userId: userId)
            if let pregnancy = currentPregnancy {
                loadDailyInfo(for: pregnancy)
            }
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func createPregnancy(userId: String, dueDate: Date, babyName: String?, babyGender: Pregnancy.BabyGender?) async {
        isLoading = true
        errorMessage = nil

        do {
            var pregnancy = Pregnancy(
                userId: userId,
                dueDate: dueDate,
                babyName: babyName,
                babyGender: babyGender
            )

            let pregnancyId = try await firestoreService.savePregnancy(pregnancy)
            pregnancy.id = pregnancyId
            currentPregnancy = pregnancy
            loadDailyInfo(for: pregnancy)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func updatePregnancy(_ pregnancy: Pregnancy) async {
        isLoading = true
        errorMessage = nil

        do {
            try await firestoreService.updatePregnancy(pregnancy)
            currentPregnancy = pregnancy
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    private func loadDailyInfo(for pregnancy: Pregnancy) {
        dailyInfo = DailyInfoProvider.getInfo(for: pregnancy.currentWeek, day: pregnancy.currentDay)
    }

    func refreshDailyInfo() {
        if let pregnancy = currentPregnancy {
            loadDailyInfo(for: pregnancy)
        }
    }
}
