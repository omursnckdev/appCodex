import SwiftUI

struct ProgressCard: View {
    let pregnancy: Pregnancy

    var body: some View {
        VStack(spacing: Theme.Spacing.medium) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                    Text("Week \(pregnancy.currentWeek)")
                        .font(Theme.Fonts.largeTitle)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("Day \(pregnancy.currentDay) of 280")
                        .font(Theme.Fonts.subheadline)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: Theme.Spacing.tiny) {
                    Text("\(pregnancy.daysRemaining)")
                        .font(Theme.Fonts.title1)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("days to go")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                        .fill(Theme.Colors.secondaryBackground)
                        .frame(height: 12)

                    // Progress
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                        .fill(
                            LinearGradient(
                                colors: [Theme.Colors.primaryPink, Theme.Colors.secondaryLavender],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * pregnancy.progressPercentage, height: 12)
                }
            }
            .frame(height: 12)

            // Due date
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(Theme.Colors.textSecondary)
                Text("Due Date: \(pregnancy.dueDate, style: .date)")
                    .font(Theme.Fonts.callout)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.large)
        .background(
            LinearGradient(
                colors: [Theme.Colors.primaryPink.opacity(0.3), Theme.Colors.accentPeach.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
    }
}
