import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @StateObject private var pregnancyViewModel = PregnancyViewModel()
    @StateObject private var geminiService = GeminiService()

    @State private var dailyTip: String?
    @State private var isLoadingTip = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    if let pregnancy = pregnancyViewModel.currentPregnancy {
                        // Progress Card
                        ProgressCard(pregnancy: pregnancy)
                            .padding(.horizontal, Theme.Spacing.large)

                        // Daily Development
                        if let dailyInfo = pregnancyViewModel.dailyInfo {
                            DailyDevelopmentCard(dailyInfo: dailyInfo)
                                .padding(.horizontal, Theme.Spacing.large)
                        }

                        // Daily Tip from AI
                        if let tip = dailyTip {
                            TipCard(tip: tip)
                                .padding(.horizontal, Theme.Spacing.large)
                        } else if isLoadingTip {
                            ProgressView()
                                .padding()
                        }

                        // Quick Actions
                        QuickActionsCard()
                            .padding(.horizontal, Theme.Spacing.large)

                    } else if pregnancyViewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        Text("Loading your pregnancy information...")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .padding()
                    }
                }
                .padding(.vertical, Theme.Spacing.large)
            }
            .background(Theme.Colors.background)
            .navigationTitle("Your Journey")
            .navigationBarTitleDisplayMode(.large)
            .task {
                if let userId = authViewModel.currentUserId {
                    await pregnancyViewModel.loadActivePregnancy(userId: userId)

                    if let pregnancy = pregnancyViewModel.currentPregnancy {
                        appState.currentPregnancy = pregnancy
                        await loadDailyTip(pregnancy: pregnancy)
                    }
                }
            }
            .refreshable {
                if let userId = authViewModel.currentUserId {
                    await pregnancyViewModel.loadActivePregnancy(userId: userId)

                    if let pregnancy = pregnancyViewModel.currentPregnancy {
                        await loadDailyTip(pregnancy: pregnancy)
                    }
                }
            }
        }
    }

    private func loadDailyTip(pregnancy: Pregnancy) async {
        isLoadingTip = true
        do {
            dailyTip = try await geminiService.generatePersonalizedTip(
                week: pregnancy.currentWeek,
                recentMoods: [],
                symptoms: []
            )
        } catch {
            // Silently fail - tip is optional
        }
        isLoadingTip = false
    }
}

struct DailyDevelopmentCard: View {
    let dailyInfo: DailyInfo

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            // Header with baby size
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                    Text("Today's Development")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(dailyInfo.title)
                        .font(Theme.Fonts.title2)
                        .foregroundColor(Theme.Colors.textPrimary)
                }

                Spacer()

                // Baby size icon
                VStack(spacing: Theme.Spacing.tiny) {
                    Image(systemName: "circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(Theme.Colors.primaryPink)

                    Text(dailyInfo.babySize.comparison)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            Divider()

            // Baby Development
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Label("Baby's Development", systemImage: "heart.fill")
                    .font(Theme.Fonts.subheadline)
                    .foregroundColor(Theme.Colors.primaryPink)

                Text(dailyInfo.babyDevelopment)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Divider()

            // Mother's Changes
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Label("What You Might Feel", systemImage: "figure.stand")
                    .font(Theme.Fonts.subheadline)
                    .foregroundColor(Theme.Colors.secondaryLavender)

                Text(dailyInfo.motherChanges)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            // View More Button
            NavigationLink(destination: DailyDetailView(dailyInfo: dailyInfo)) {
                HStack {
                    Text("View Full Details")
                        .font(Theme.Fonts.callout)
                        .fontWeight(.medium)
                    Image(systemName: "arrow.right")
                }
                .foregroundColor(Theme.Colors.primaryPink)
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
    }
}

struct TipCard: View {
    let tip: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(Theme.Colors.accentPeach)
                Text("AI Tip")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
            }

            Text(tip)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(Theme.Spacing.large)
        .background(
            LinearGradient(
                colors: [Theme.Colors.accentPeach.opacity(0.3), Theme.Colors.softMint.opacity(0.3)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

struct QuickActionsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text("Quick Actions")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            HStack(spacing: Theme.Spacing.medium) {
                QuickActionButton(
                    icon: "face.smiling.fill",
                    title: "Log Mood",
                    color: Theme.Colors.primaryPink
                ) {
                    // Navigate to mood tracker
                }

                QuickActionButton(
                    icon: "book.fill",
                    title: "Read Tips",
                    color: Theme.Colors.secondaryLavender
                ) {
                    // Navigate to tips
                }

                QuickActionButton(
                    icon: "photo.fill",
                    title: "View 3D",
                    color: Theme.Colors.accentPeach
                ) {
                    // Navigate to 3D view
                }
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.small) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 50, height: 50)
                    .background(color.opacity(0.2))
                    .cornerRadius(Theme.CornerRadius.medium)

                Text(title)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
