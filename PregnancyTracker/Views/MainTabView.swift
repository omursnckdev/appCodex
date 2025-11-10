import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var localizationManager = LocalizationManager.shared

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(localizationManager.localized("home"), systemImage: "house.fill")
                }
                .tag(0)

            BabyDevelopmentView()
                .tabItem {
                    Label(localizationManager.localized("baby"), systemImage: "heart.circle.fill")
                }
                .tag(1)

            MoodTrackerView()
                .tabItem {
                    Label(localizationManager.localized("mood"), systemImage: "face.smiling.fill")
                }
                .tag(2)

            MoreFeaturesView()
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle.fill")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label(localizationManager.localized("profile"), systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(Theme.Colors.primaryPink)
        .preferredColorScheme(themeManager.colorScheme)
        .environmentObject(themeManager)
        .environmentObject(localizationManager)
    }
}

// MARK: - More Features View

struct MoreFeaturesView: View {
    @EnvironmentObject var localizationManager: LocalizationManager

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Header
                    VStack(spacing: Theme.Spacing.small) {
                        Text("More Features")
                            .font(Theme.Fonts.title1)
                            .foregroundColor(Theme.Colors.textPrimary)

                        Text("Explore additional tools and features")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)

                    // Feature Cards
                    VStack(spacing: Theme.Spacing.medium) {
                        NavigationLink(destination: ContractionTimerView()) {
                            FeatureCard(
                                icon: "waveform.path.ecg",
                                title: localizationManager.localized("contraction_timer"),
                                description: "Track and time your contractions",
                                color: Theme.Colors.primaryPink
                            )
                        }

                        NavigationLink(destination: HospitalBagView()) {
                            FeatureCard(
                                icon: "bag.fill",
                                title: localizationManager.localized("hospital_bag"),
                                description: "Prepare for the big day",
                                color: Theme.Colors.accentPeach
                            )
                        }

                        NavigationLink(destination: ChildPredictionView()) {
                            FeatureCard(
                                icon: "photo.on.rectangle.angled",
                                title: localizationManager.localized("future"),
                                description: "AI-powered child prediction",
                                color: Theme.Colors.secondaryLavender
                            )
                        }

                        NavigationLink(destination: HealthIntegrationView()) {
                            FeatureCard(
                                icon: "heart.text.square.fill",
                                title: localizationManager.localized("health_integration"),
                                description: "Sync with Apple Health",
                                color: Theme.Colors.softMint
                            )
                        }

                        NavigationLink(destination: PartnerSharingView()) {
                            FeatureCard(
                                icon: "person.2.fill",
                                title: localizationManager.localized("partner_access"),
                                description: "Share your journey with your partner",
                                color: Theme.Colors.info
                            )
                        }

                        Button(action: {
                            // Export PDF action will be implemented in the view
                        }) {
                            FeatureCard(
                                icon: "doc.text.fill",
                                title: localizationManager.localized("export_journal"),
                                description: "Export your pregnancy journal as PDF",
                                color: Theme.Colors.warning
                            )
                        }
                    }
                }
                .padding()
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Feature Card

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.medium) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .background(color.opacity(0.1))
                .cornerRadius(Theme.CornerRadius.medium)

            VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                Text(title)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text(description)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .padding()
        .cardStyle()
    }
}

// MARK: - Placeholder Views for Navigation

struct HealthIntegrationView: View {
    @StateObject private var healthKitService = HealthKitService.shared

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.large) {
                Text("Health Integration")
                    .font(Theme.Fonts.title1)
                    .foregroundColor(Theme.Colors.textPrimary)

                if healthKitService.isAuthorized {
                    Text("✓ Connected to Apple Health")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.success)
                } else {
                    Button(action: {
                        Task {
                            try? await healthKitService.requestAuthorization()
                        }
                    }) {
                        Text("Connect to Apple Health")
                            .primaryButtonStyle()
                    }
                }

                Text("Sync health data like weight, heart rate, and activity with your pregnancy tracker.")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .padding()
        }
        .background(Theme.Colors.background.ignoresSafeArea())
    }
}

struct PartnerSharingView: View {
    @StateObject private var partnerService = PartnerService.shared

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.large) {
                Text("Partner Sharing")
                    .font(Theme.Fonts.title1)
                    .foregroundColor(Theme.Colors.textPrimary)

                if let access = partnerService.partnerAccess {
                    VStack(spacing: Theme.Spacing.medium) {
                        Text("Access Code")
                            .font(Theme.Fonts.headline)

                        Text(access.accessCode)
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(Theme.Colors.primaryPink)
                            .padding()
                            .background(Theme.Colors.secondaryBackground)
                            .cornerRadius(Theme.CornerRadius.medium)

                        Text("Share this code with your partner")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .padding()
                    .cardStyle()
                } else {
                    Text("Generate an access code to share your pregnancy journey with your partner.")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding()

                    Button(action: {
                        Task {
                            // This would need pregnancy ID from context
                            // await partnerService.createPartnerAccess(pregnancyId: "...")
                        }
                    }) {
                        Text("Generate Access Code")
                            .primaryButtonStyle()
                    }
                }
            }
            .padding()
        }
        .background(Theme.Colors.background.ignoresSafeArea())
    }
}
