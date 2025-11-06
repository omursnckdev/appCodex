import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            BabyDevelopmentView()
                .tabItem {
                    Label("Baby", systemImage: "heart.circle.fill")
                }
                .tag(1)

            MoodTrackerView()
                .tabItem {
                    Label("Mood", systemImage: "face.smiling.fill")
                }
                .tag(2)

            ChildPredictionView()
                .tabItem {
                    Label("Future", systemImage: "photo.on.rectangle.angled")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(Theme.Colors.primaryPink)
    }
}
