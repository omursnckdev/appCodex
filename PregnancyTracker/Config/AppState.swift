import SwiftUI

class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }

    @Published var currentPregnancy: Pregnancy?

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    func completeOnboarding(with pregnancy: Pregnancy) {
        self.currentPregnancy = pregnancy
        self.hasCompletedOnboarding = true
    }

    func reset() {
        hasCompletedOnboarding = false
        currentPregnancy = nil
    }
}
