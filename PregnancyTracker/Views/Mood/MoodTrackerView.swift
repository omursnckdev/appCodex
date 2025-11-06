import SwiftUI

struct MoodTrackerView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @StateObject private var moodViewModel = MoodViewModel()

    @State private var showingAddMood = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Add Mood Button
                    Button(action: { showingAddMood = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("Log Your Mood")
                                .font(Theme.Fonts.headline)
                        }
                    }
                    .primaryButtonStyle()
                    .padding(.horizontal, Theme.Spacing.large)

                    // Mood Trends
                    if !moodViewModel.moodEntries.isEmpty {
                        MoodTrendsCard(moodViewModel: moodViewModel)
                            .padding(.horizontal, Theme.Spacing.large)

                        // Recent Mood Entries
                        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                            Text("Recent Entries")
                                .font(Theme.Fonts.headline)
                                .foregroundColor(Theme.Colors.textPrimary)
                                .padding(.horizontal, Theme.Spacing.large)

                            ForEach(moodViewModel.moodEntries) { entry in
                                MoodEntryCard(entry: entry)
                                    .padding(.horizontal, Theme.Spacing.large)
                            }
                        }
                    } else {
                        EmptyMoodState()
                            .padding(.horizontal, Theme.Spacing.large)
                    }
                }
                .padding(.vertical, Theme.Spacing.large)
            }
            .background(Theme.Colors.background)
            .navigationTitle("Mood Tracker")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddMood) {
                AddMoodView(isPresented: $showingAddMood, moodViewModel: moodViewModel)
            }
            .task {
                if let pregnancy = appState.currentPregnancy, let pregnancyId = pregnancy.id {
                    await moodViewModel.loadMoodEntries(pregnancyId: pregnancyId)
                }
            }
        }
    }
}

struct MoodTrendsCard: View {
    @ObservedObject var moodViewModel: MoodViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text("Your Mood Trends")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            // Energy Level
            HStack {
                VStack(alignment: .leading) {
                    Text("Average Energy")
                        .font(Theme.Fonts.subheadline)
                        .foregroundColor(Theme.Colors.textSecondary)

                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { level in
                            Image(systemName: level <= Int(moodViewModel.getAverageEnergyLevel()) ? "star.fill" : "star")
                                .foregroundColor(Theme.Colors.accentPeach)
                        }
                    }
                }

                Spacer()

                Text(String(format: "%.1f / 5", moodViewModel.getAverageEnergyLevel()))
                    .font(Theme.Fonts.title3)
                    .foregroundColor(Theme.Colors.textPrimary)
            }

            Divider()

            // Most Common Moods
            Text("Most Common Moods")
                .font(Theme.Fonts.subheadline)
                .foregroundColor(Theme.Colors.textSecondary)

            let sortedTrends = moodViewModel.getMoodTrend().sorted { $0.value > $1.value }.prefix(3)

            VStack(spacing: Theme.Spacing.small) {
                ForEach(Array(sortedTrends), id: \.key) { mood, count in
                    HStack {
                        Text(mood.emoji)
                        Text(mood.rawValue)
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)

                        Spacer()

                        Text("\(count) times")
                            .font(Theme.Fonts.callout)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
    }
}

struct MoodEntryCard: View {
    let entry: MoodEntry

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            // Header
            HStack {
                HStack(spacing: Theme.Spacing.small) {
                    Text(entry.mood.emoji)
                        .font(.title2)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.mood.rawValue)
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)

                        Text(entry.date, style: .date)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }

                Spacer()

                // Energy level
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { level in
                        Image(systemName: level <= entry.energyLevel ? "star.fill" : "star")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.accentPeach)
                    }
                }
            }

            // Notes
            if let notes = entry.notes, !notes.isEmpty {
                Text(notes)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            // Symptoms
            if !entry.symptoms.isEmpty {
                FlowLayout(spacing: Theme.Spacing.small) {
                    ForEach(entry.symptoms, id: \.self) { symptom in
                        Text(symptom)
                            .font(Theme.Fonts.caption)
                            .padding(.horizontal, Theme.Spacing.small)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.secondaryBackground)
                            .cornerRadius(Theme.CornerRadius.small)
                    }
                }
            }

            // AI Response
            if let aiResponse = entry.aiResponse {
                Divider()

                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(Theme.Colors.primaryPink)
                        Text("AI Support")
                            .font(Theme.Fonts.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }

                    Text(aiResponse)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .padding(Theme.Spacing.medium)
                .background(Theme.Colors.primaryPink.opacity(0.1))
                .cornerRadius(Theme.CornerRadius.medium)
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

struct EmptyMoodState: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Image(systemName: "face.smiling")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(Theme.Colors.textTertiary)

            Text("No mood entries yet")
                .font(Theme.Fonts.title3)
                .foregroundColor(Theme.Colors.textPrimary)

            Text("Start tracking your emotional journey by logging your first mood entry.")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Spacing.extraLarge)
        .frame(maxWidth: .infinity)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

// Simple flow layout for symptoms tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.maxHeight + spacing } - spacing
        return CGSize(width: proposal.width ?? 0, height: max(height, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY

        for row in rows {
            var x = bounds.minX

            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += size.width + spacing
            }

            y += row.maxHeight + spacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [(indices: [Int], maxHeight: CGFloat)] {
        var rows: [(indices: [Int], maxHeight: CGFloat)] = []
        var currentRow: [Int] = []
        var currentRowWidth: CGFloat = 0
        var currentRowMaxHeight: CGFloat = 0

        let maxWidth = proposal.width ?? .infinity

        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)

            if currentRowWidth + size.width > maxWidth, !currentRow.isEmpty {
                rows.append((currentRow, currentRowMaxHeight))
                currentRow = []
                currentRowWidth = 0
                currentRowMaxHeight = 0
            }

            currentRow.append(index)
            currentRowWidth += size.width + spacing
            currentRowMaxHeight = max(currentRowMaxHeight, size.height)
        }

        if !currentRow.isEmpty {
            rows.append((currentRow, currentRowMaxHeight))
        }

        return rows
    }
}
