import SwiftUI
import SceneKit

struct BabyDevelopmentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedWeek: Int = 1

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if let pregnancy = appState.currentPregnancy {
                    // Week selector
                    WeekSelector(currentWeek: pregnancy.currentWeek, selectedWeek: $selectedWeek)
                        .padding(.vertical, Theme.Spacing.medium)
                        .background(Theme.Colors.cardBackground)

                    ScrollView {
                        VStack(spacing: Theme.Spacing.large) {
                            // 3D Model View
                            Baby3DModelView(week: selectedWeek)
                                .frame(height: 300)
                                .padding(.horizontal, Theme.Spacing.large)

                            // Week Information
                            let dailyInfo = DailyInfoProvider.getInfo(for: selectedWeek, day: 1)

                            VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                                Text("Week \(selectedWeek)")
                                    .font(Theme.Fonts.largeTitle)
                                    .foregroundColor(Theme.Colors.textPrimary)

                                // Size Comparison
                                HStack {
                                    Image(systemName: "circle.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.Colors.primaryPink)

                                    VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                                        Text(dailyInfo.babySize.comparison)
                                            .font(Theme.Fonts.title3)
                                            .foregroundColor(Theme.Colors.textPrimary)

                                        Text(String(format: "%.1f cm • %.0f g", dailyInfo.babySize.lengthCM, dailyInfo.babySize.weightGrams))
                                            .font(Theme.Fonts.callout)
                                            .foregroundColor(Theme.Colors.textSecondary)
                                    }

                                    Spacer()
                                }
                                .padding(Theme.Spacing.medium)
                                .background(Theme.Colors.primaryPink.opacity(0.1))
                                .cornerRadius(Theme.CornerRadius.medium)

                                Divider()

                                // Development Details
                                Text(dailyInfo.babyDevelopment)
                                    .font(Theme.Fonts.body)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                            .padding(Theme.Spacing.large)
                            .background(Theme.Colors.cardBackground)
                            .cornerRadius(Theme.CornerRadius.large)
                            .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
                            .padding(.horizontal, Theme.Spacing.large)

                            // Milestones
                            MilestonesCard(week: selectedWeek)
                                .padding(.horizontal, Theme.Spacing.large)
                        }
                        .padding(.vertical, Theme.Spacing.large)
                    }
                    .background(Theme.Colors.background)
                } else {
                    Text("Loading pregnancy information...")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .navigationTitle("Baby's Growth")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                if let pregnancy = appState.currentPregnancy {
                    selectedWeek = pregnancy.currentWeek
                }
            }
        }
    }
}

struct WeekSelector: View {
    let currentWeek: Int
    @Binding var selectedWeek: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.small) {
                ForEach(1...40, id: \.self) { week in
                    WeekButton(
                        week: week,
                        isSelected: selectedWeek == week,
                        isCurrent: currentWeek == week
                    ) {
                        withAnimation {
                            selectedWeek = week
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.large)
        }
    }
}

struct WeekButton: View {
    let week: Int
    let isSelected: Bool
    let isCurrent: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.tiny) {
                Text("\(week)")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(isSelected ? .white : Theme.Colors.textPrimary)

                if isCurrent {
                    Circle()
                        .fill(isSelected ? .white : Theme.Colors.primaryPink)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(width: 50, height: 50)
            .background(
                isSelected ?
                    LinearGradient(
                        colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                        startPoint: .top,
                        endPoint: .bottom
                    ) :
                    LinearGradient(
                        colors: [Theme.Colors.secondaryBackground, Theme.Colors.secondaryBackground],
                        startPoint: .top,
                        endPoint: .bottom
                    )
            )
            .cornerRadius(Theme.CornerRadius.medium)
        }
    }
}

struct Baby3DModelView: View {
    let week: Int

    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Theme.Colors.primaryPink.opacity(0.2),
                    Theme.Colors.secondaryLavender.opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Note: In a production app, you would load actual 3D models here
            // For now, we'll show a placeholder with instructions
            VStack(spacing: Theme.Spacing.medium) {
                Image(systemName: "cube.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(Theme.Colors.primaryPink)

                Text("Week \(week) 3D Model")
                    .font(Theme.Fonts.title3)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("3D models will be displayed here")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
    }
}

// Note: To add actual 3D models, you would use SceneKit or RealityKit
// Example with SceneKit:
/*
struct Baby3DSceneView: UIViewRepresentable {
    let week: Int

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.scene = SCNScene()
        sceneView.autoenablesDefaultLighting = true
        sceneView.allowsCameraControl = true

        // Load your 3D model for the specific week
        if let modelScene = SCNScene(named: "baby_week_\(week).usdz") {
            sceneView.scene = modelScene
        }

        return sceneView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}
*/

struct MilestonesCard: View {
    let week: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(Theme.Colors.accentPeach)
                Text("Key Milestones")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                ForEach(getMilestones(for: week), id: \.self) { milestone in
                    HStack(alignment: .top, spacing: Theme.Spacing.small) {
                        Text("✨")
                        Text(milestone)
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }

    private func getMilestones(for week: Int) -> [String] {
        switch week {
        case 1...4:
            return ["Implantation occurs", "Neural tube begins forming", "Heart starts to develop"]
        case 5...8:
            return ["Heartbeat detectable", "Arms and legs forming", "Major organs developing"]
        case 9...12:
            return ["All organs formed", "Baby can move", "Reflexes developing"]
        case 13...16:
            return ["Gender may be visible", "Baby can hear sounds", "Hair growing"]
        case 17...20:
            return ["You can feel movements", "Baby developing sleep patterns", "Vernix coating skin"]
        case 21...24:
            return ["Lungs developing rapidly", "Brain growing quickly", "Baby can respond to sounds"]
        case 25...28:
            return ["Eyes can open", "Baby gaining weight", "Regular sleep-wake cycles"]
        case 29...32:
            return ["Bones hardening", "Fat accumulating", "Immune system developing"]
        case 33...36:
            return ["Moving into position", "Lungs nearly mature", "Gaining 1/2 pound per week"]
        case 37...40:
            return ["Full term!", "Ready for birth", "All systems mature"]
        default:
            return ["Baby continuing to develop"]
        }
    }
}
