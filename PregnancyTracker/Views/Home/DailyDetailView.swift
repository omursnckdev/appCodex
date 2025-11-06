import SwiftUI

struct DailyDetailView: View {
    let dailyInfo: DailyInfo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                // Header
                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    Text(dailyInfo.title)
                        .font(Theme.Fonts.largeTitle)
                        .foregroundColor(Theme.Colors.textPrimary)

                    HStack {
                        Text("Week \(dailyInfo.week), Day \(dailyInfo.day)")
                            .font(Theme.Fonts.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)

                        Spacer()

                        HStack(spacing: Theme.Spacing.tiny) {
                            Image(systemName: "circle.fill")
                                .foregroundColor(Theme.Colors.primaryPink)
                            Text(dailyInfo.babySize.comparison)
                                .font(Theme.Fonts.callout)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.large)

                // Baby Size Details
                InfoSection(
                    title: "Baby's Size",
                    icon: "ruler",
                    color: Theme.Colors.primaryPink
                ) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                        HStack {
                            Text("Length:")
                                .font(Theme.Fonts.callout)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text(String(format: "%.1f cm", dailyInfo.babySize.lengthCM))
                                .font(Theme.Fonts.callout)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }

                        HStack {
                            Text("Weight:")
                                .font(Theme.Fonts.callout)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text(String(format: "%.0f g", dailyInfo.babySize.weightGrams))
                                .font(Theme.Fonts.callout)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                    }
                }

                // Baby Development
                InfoSection(
                    title: "Baby's Development",
                    icon: "heart.fill",
                    color: Theme.Colors.primaryPink
                ) {
                    Text(dailyInfo.babyDevelopment)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                // Mother's Changes
                InfoSection(
                    title: "What You Might Experience",
                    icon: "figure.stand",
                    color: Theme.Colors.secondaryLavender
                ) {
                    Text(dailyInfo.motherChanges)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                // Tips
                if !dailyInfo.tips.isEmpty {
                    InfoSection(
                        title: "Helpful Tips",
                        icon: "lightbulb.fill",
                        color: Theme.Colors.softMint
                    ) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                            ForEach(dailyInfo.tips, id: \.self) { tip in
                                HStack(alignment: .top, spacing: Theme.Spacing.small) {
                                    Text("•")
                                        .foregroundColor(Theme.Colors.textSecondary)
                                    Text(tip)
                                        .font(Theme.Fonts.body)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                    }
                }

                // Cautions
                if !dailyInfo.cautions.isEmpty {
                    InfoSection(
                        title: "Important Cautions",
                        icon: "exclamationmark.triangle.fill",
                        color: Theme.Colors.warning
                    ) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                            ForEach(dailyInfo.cautions, id: \.self) { caution in
                                HStack(alignment: .top, spacing: Theme.Spacing.small) {
                                    Text("⚠️")
                                    Text(caution)
                                        .font(Theme.Fonts.body)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                    }
                }

                // Beneficial Activities
                if !dailyInfo.beneficialActivities.isEmpty {
                    InfoSection(
                        title: "Beneficial Activities",
                        icon: "checkmark.circle.fill",
                        color: Theme.Colors.success
                    ) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                            ForEach(dailyInfo.beneficialActivities, id: \.self) { activity in
                                HStack(alignment: .top, spacing: Theme.Spacing.small) {
                                    Text("✓")
                                        .foregroundColor(Theme.Colors.success)
                                    Text(activity)
                                        .font(Theme.Fonts.body)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                    }
                }

                // Activities to Avoid
                if !dailyInfo.avoidActivities.isEmpty {
                    InfoSection(
                        title: "Activities to Avoid",
                        icon: "xmark.circle.fill",
                        color: Theme.Colors.error
                    ) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                            ForEach(dailyInfo.avoidActivities, id: \.self) { activity in
                                HStack(alignment: .top, spacing: Theme.Spacing.small) {
                                    Text("✗")
                                        .foregroundColor(Theme.Colors.error)
                                    Text(activity)
                                        .font(Theme.Fonts.body)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.vertical, Theme.Spacing.large)
        }
        .background(Theme.Colors.background)
        .navigationTitle("Daily Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoSection<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
            }

            content
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
        .padding(.horizontal, Theme.Spacing.large)
    }
}
