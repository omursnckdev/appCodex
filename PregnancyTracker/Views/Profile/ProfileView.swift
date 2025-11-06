import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @StateObject private var pregnancyViewModel = PregnancyViewModel()

    @State private var showingEditProfile = false
    @State private var showingSignOutAlert = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Profile Header
                    VStack(spacing: Theme.Spacing.medium) {
                        // Profile Image Placeholder
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(Theme.Colors.primaryPink)

                        if let userId = authViewModel.currentUserId {
                            Text(userId)
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                    }
                    .padding(Theme.Spacing.large)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [
                                Theme.Colors.primaryPink.opacity(0.2),
                                Theme.Colors.accentPeach.opacity(0.2)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(Theme.CornerRadius.large)
                    .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
                    .padding(.horizontal, Theme.Spacing.large)

                    // Pregnancy Details
                    if let pregnancy = appState.currentPregnancy {
                        PregnancyDetailsCard(pregnancy: pregnancy)
                            .padding(.horizontal, Theme.Spacing.large)
                    }

                    // Settings Section
                    VStack(spacing: Theme.Spacing.small) {
                        Text("Settings")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, Theme.Spacing.large)

                        VStack(spacing: 0) {
                            SettingsRow(
                                icon: "person.fill",
                                title: "Edit Profile",
                                color: Theme.Colors.primaryPink
                            ) {
                                showingEditProfile = true
                            }

                            Divider()
                                .padding(.leading, 60)

                            SettingsRow(
                                icon: "bell.fill",
                                title: "Notifications",
                                color: Theme.Colors.secondaryLavender
                            ) {
                                // Navigate to notifications settings
                            }

                            Divider()
                                .padding(.leading, 60)

                            SettingsRow(
                                icon: "lock.fill",
                                title: "Privacy",
                                color: Theme.Colors.accentPeach
                            ) {
                                // Navigate to privacy settings
                            }

                            Divider()
                                .padding(.leading, 60)

                            SettingsRow(
                                icon: "questionmark.circle.fill",
                                title: "Help & Support",
                                color: Theme.Colors.info
                            ) {
                                // Navigate to help
                            }

                            Divider()
                                .padding(.leading, 60)

                            SettingsRow(
                                icon: "info.circle.fill",
                                title: "About",
                                color: Theme.Colors.softMint
                            ) {
                                // Navigate to about
                            }
                        }
                        .background(Theme.Colors.cardBackground)
                        .cornerRadius(Theme.CornerRadius.large)
                        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
                        .padding(.horizontal, Theme.Spacing.large)
                    }

                    // Sign Out Button
                    Button(action: { showingSignOutAlert = true }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign Out")
                        }
                    }
                    .secondaryButtonStyle()
                    .padding(.horizontal, Theme.Spacing.large)

                    // App Version
                    Text("Version 1.0.0")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textTertiary)
                        .padding(.bottom, Theme.Spacing.large)
                }
                .padding(.vertical, Theme.Spacing.large)
            }
            .background(Theme.Colors.background)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                    appState.reset()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

struct PregnancyDetailsCard: View {
    let pregnancy: Pregnancy

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text("Pregnancy Details")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: Theme.Spacing.small) {
                DetailRow(label: "Due Date", value: pregnancy.dueDate.formatted(date: .long, time: .omitted))
                DetailRow(label: "Current Week", value: "Week \(pregnancy.currentWeek)")
                DetailRow(label: "Days Remaining", value: "\(pregnancy.daysRemaining) days")

                if let babyName = pregnancy.babyName {
                    DetailRow(label: "Baby's Name", value: babyName)
                }

                if let gender = pregnancy.babyGender {
                    DetailRow(label: "Gender", value: gender.rawValue)
                }
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(Theme.Fonts.callout)
                .foregroundColor(Theme.Colors.textSecondary)

            Spacer()

            Text(value)
                .font(Theme.Fonts.callout)
                .fontWeight(.medium)
                .foregroundColor(Theme.Colors.textPrimary)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.medium) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 30)

                Text(title)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.textTertiary)
            }
            .padding(Theme.Spacing.medium)
        }
    }
}
