import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @StateObject private var pregnancyViewModel = PregnancyViewModel()

    @State private var currentStep = 0
    @State private var dueDate = Date()
    @State private var babyName = ""
    @State private var selectedGender: Pregnancy.BabyGender? = .surprise

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Theme.Colors.primaryPink.opacity(0.2),
                    Theme.Colors.secondaryLavender.opacity(0.2),
                    Theme.Colors.softMint.opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress indicator
                OnboardingProgressBar(currentStep: currentStep, totalSteps: 3)
                    .padding(.top, Theme.Spacing.large)

                TabView(selection: $currentStep) {
                    WelcomeStep()
                        .tag(0)

                    DueDateStep(dueDate: $dueDate)
                        .tag(1)

                    BabyInfoStep(babyName: $babyName, selectedGender: $selectedGender)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Navigation buttons
                HStack(spacing: Theme.Spacing.medium) {
                    if currentStep > 0 {
                        CustomButton(
                            title: "Back",
                            action: {
                                withAnimation {
                                    currentStep -= 1
                                }
                            },
                            style: .secondary
                        )
                    }

                    CustomButton(
                        title: currentStep == 2 ? "Get Started" : "Next",
                        action: {
                            if currentStep == 2 {
                                completeOnboarding()
                            } else {
                                withAnimation {
                                    currentStep += 1
                                }
                            }
                        },
                        isLoading: pregnancyViewModel.isLoading
                    )
                }
                .padding(Theme.Spacing.large)
            }
        }
    }

    private func completeOnboarding() {
        guard let userId = authViewModel.currentUserId else { return }

        Task {
            await pregnancyViewModel.createPregnancy(
                userId: userId,
                dueDate: dueDate,
                babyName: babyName.isEmpty ? nil : babyName,
                babyGender: selectedGender
            )

            if let pregnancy = pregnancyViewModel.currentPregnancy {
                await MainActor.run {
                    appState.completeOnboarding(with: pregnancy)
                }
            }
        }
    }
}

struct OnboardingProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.small) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Capsule()
                    .fill(step <= currentStep ? Theme.Colors.primaryPink : Theme.Colors.secondaryBackground)
                    .frame(height: 4)
                    .animation(.easeInOut, value: currentStep)
            }
        }
        .padding(.horizontal, Theme.Spacing.large)
    }
}

struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            Spacer()

            Image(systemName: "heart.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(Theme.Colors.primaryPink)

            VStack(spacing: Theme.Spacing.medium) {
                Text("Welcome to Your Journey")
                    .font(Theme.Fonts.largeTitle)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("We're here to support you every day of your pregnancy with personalized insights, mood tracking, and AI-powered guidance.")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.large)
            }

            Spacer()

            VStack(spacing: Theme.Spacing.small) {
                FeatureRow(icon: "calendar.badge.clock", title: "Daily Updates", description: "Track your baby's growth day by day")
                FeatureRow(icon: "心.fill", title: "Mood Support", description: "AI-powered emotional wellness companion")
                FeatureRow(icon: "person.2.fill", title: "Family Moments", description: "Visualize your future with AI predictions")
            }
            .padding(Theme.Spacing.large)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.large)
            .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
            .padding(.horizontal, Theme.Spacing.large)

            Spacer()
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: Theme.Spacing.medium) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Theme.Colors.primaryPink)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                Text(title)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text(description)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Spacer()
        }
    }
}

struct DueDateStep: View {
    @Binding var dueDate: Date

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            Spacer()

            Image(systemName: "calendar.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(Theme.Colors.secondaryLavender)

            VStack(spacing: Theme.Spacing.medium) {
                Text("When is your due date?")
                    .font(Theme.Fonts.title1)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("This helps us provide you with accurate daily information and track your baby's development.")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.large)
            }

            DatePicker(
                "Due Date",
                selection: $dueDate,
                in: Date()...Calendar.current.date(byAdding: .month, value: 10, to: Date())!,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .padding(Theme.Spacing.large)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.large)
            .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
            .padding(.horizontal, Theme.Spacing.large)

            Spacer()
        }
    }
}

struct BabyInfoStep: View {
    @Binding var babyName: String
    @Binding var selectedGender: Pregnancy.BabyGender?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.large) {
                Spacer()

                Image(systemName: "figure.and.child.holdinghands")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(Theme.Colors.accentPeach)

                VStack(spacing: Theme.Spacing.medium) {
                    Text("Tell us about your baby")
                        .font(Theme.Fonts.title1)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("These details are optional and can be updated anytime.")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.large)
                }

                VStack(spacing: Theme.Spacing.large) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                        Text("Baby's Name (Optional)")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        CustomTextField(placeholder: "Enter a name or nickname", text: $babyName)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                        Text("Gender")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        HStack(spacing: Theme.Spacing.medium) {
                            ForEach(Pregnancy.BabyGender.allCases, id: \.self) { gender in
                                GenderButton(
                                    gender: gender,
                                    isSelected: selectedGender == gender
                                ) {
                                    selectedGender = gender
                                }
                            }
                        }
                    }
                }
                .padding(Theme.Spacing.large)
                .background(Theme.Colors.cardBackground)
                .cornerRadius(Theme.CornerRadius.large)
                .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
                .padding(.horizontal, Theme.Spacing.large)

                Spacer()
            }
        }
    }
}

struct GenderButton: View {
    let gender: Pregnancy.BabyGender
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.small) {
                Image(systemName: iconName)
                    .font(.title2)
                Text(gender.rawValue)
                    .font(Theme.Fonts.callout)
            }
            .foregroundColor(isSelected ? Theme.Colors.textPrimary : Theme.Colors.textSecondary)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                isSelected ?
                    LinearGradient(
                        colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        colors: [Theme.Colors.secondaryBackground, Theme.Colors.secondaryBackground],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
            )
            .cornerRadius(Theme.CornerRadius.medium)
        }
    }

    private var iconName: String {
        switch gender {
        case .boy: return "figure.dress.line.vertical.figure"
        case .girl: return "figure.dress.line.vertical.figure"
        case .surprise: return "sparkles"
        }
    }
}
