import SwiftUI

struct AddMoodView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @Binding var isPresented: Bool
    @ObservedObject var moodViewModel: MoodViewModel

    @State private var selectedMood: MoodEntry.Mood = .calm
    @State private var notes = ""
    @State private var selectedSymptoms: Set<String> = []
    @State private var energyLevel = 3

    let commonSymptoms = [
        "Nausea", "Fatigue", "Back pain", "Headache",
        "Heartburn", "Swelling", "Insomnia", "Anxiety",
        "Food cravings", "Mood swings", "Shortness of breath"
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Mood Selection
                    VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                        Text("How are you feeling?")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: Theme.Spacing.medium) {
                            ForEach(MoodEntry.Mood.allCases, id: \.self) { mood in
                                MoodSelectionButton(
                                    mood: mood,
                                    isSelected: selectedMood == mood
                                ) {
                                    selectedMood = mood
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.large)
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(Theme.CornerRadius.large)
                    .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)

                    // Energy Level
                    VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                        Text("Energy Level")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        HStack {
                            ForEach(1...5, id: \.self) { level in
                                Button(action: { energyLevel = level }) {
                                    Image(systemName: level <= energyLevel ? "star.fill" : "star")
                                        .font(.title2)
                                        .foregroundColor(
                                            level <= energyLevel ?
                                            Theme.Colors.accentPeach :
                                            Theme.Colors.textTertiary
                                        )
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.large)
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(Theme.CornerRadius.large)
                    .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)

                    // Symptoms
                    VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                        Text("Any symptoms?")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        FlowLayout(spacing: Theme.Spacing.small) {
                            ForEach(commonSymptoms, id: \.self) { symptom in
                                SymptomToggle(
                                    symptom: symptom,
                                    isSelected: selectedSymptoms.contains(symptom)
                                ) {
                                    if selectedSymptoms.contains(symptom) {
                                        selectedSymptoms.remove(symptom)
                                    } else {
                                        selectedSymptoms.insert(symptom)
                                    }
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.large)
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(Theme.CornerRadius.large)
                    .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)

                    // Notes
                    VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                        Text("Notes (Optional)")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        TextEditor(text: $notes)
                            .frame(height: 120)
                            .padding(Theme.Spacing.small)
                            .background(Theme.Colors.secondaryBackground)
                            .cornerRadius(Theme.CornerRadius.medium)
                            .font(Theme.Fonts.body)
                    }
                    .padding(Theme.Spacing.large)
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(Theme.CornerRadius.large)
                    .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)

                    // Save Button
                    CustomButton(
                        title: "Save Mood Entry",
                        action: saveMood,
                        isLoading: moodViewModel.isLoading
                    )
                }
                .padding(Theme.Spacing.large)
            }
            .background(Theme.Colors.background)
            .navigationTitle("Log Your Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }

    private func saveMood() {
        guard let userId = authViewModel.currentUserId,
              let pregnancy = appState.currentPregnancy,
              let pregnancyId = pregnancy.id else {
            return
        }

        Task {
            await moodViewModel.saveMoodEntry(
                userId: userId,
                pregnancyId: pregnancyId,
                mood: selectedMood,
                notes: notes.isEmpty ? nil : notes,
                symptoms: Array(selectedSymptoms),
                energyLevel: energyLevel,
                currentWeek: pregnancy.currentWeek
            )

            if moodViewModel.errorMessage == nil {
                isPresented = false
            }
        }
    }
}

struct MoodSelectionButton: View {
    let mood: MoodEntry.Mood
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.small) {
                Text(mood.emoji)
                    .font(.system(size: 32))

                Text(mood.rawValue)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(isSelected ? Theme.Colors.textPrimary : Theme.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.medium)
            .background(
                isSelected ?
                    colorForMood(mood).opacity(0.3) :
                    Theme.Colors.secondaryBackground
            )
            .cornerRadius(Theme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                    .stroke(isSelected ? colorForMood(mood) : Color.clear, lineWidth: 2)
            )
        }
    }

    private func colorForMood(_ mood: MoodEntry.Mood) -> Color {
        switch mood {
        case .joyful, .excited:
            return Theme.Colors.joyfulGreen
        case .calm:
            return Theme.Colors.calmBlue
        case .anxious, .worried:
            return Theme.Colors.anxiousOrange
        case .tired, .uncomfortable:
            return Theme.Colors.tiredPurple
        case .emotional:
            return Theme.Colors.primaryPink
        }
    }
}

struct SymptomToggle: View {
    let symptom: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(symptom)
                .font(Theme.Fonts.callout)
                .foregroundColor(isSelected ? .white : Theme.Colors.textPrimary)
                .padding(.horizontal, Theme.Spacing.medium)
                .padding(.vertical, Theme.Spacing.small)
                .background(
                    isSelected ?
                        Theme.Colors.primaryPink :
                        Theme.Colors.secondaryBackground
                )
                .cornerRadius(Theme.CornerRadius.medium)
        }
    }
}
