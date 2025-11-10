import SwiftUI

@main
struct PregnancyTrackerWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchMainView()
        }
    }
}

// MARK: - Watch Main View

struct WatchMainView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            WatchOverviewView()
                .tag(0)

            WatchContractionTimerView()
                .tag(1)

            WatchMoodTrackerView()
                .tag(2)
        }
        .tabViewStyle(.page)
    }
}

// MARK: - Watch Overview View

struct WatchOverviewView: View {
    // In a real app, this would sync with iPhone app via WatchConnectivity
    @State private var currentWeek = 20
    @State private var currentDay = 140
    @State private var daysRemaining = 140
    @State private var progress: Double = 0.5

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header
                Text("Pregnancy")
                    .font(.headline)
                    .foregroundColor(.pink)

                // Week display
                VStack(spacing: 4) {
                    Text("Week")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    Text("\(currentWeek)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }

                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.3), lineWidth: 8)
                        .frame(width: 100, height: 100)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            AngularGradient(
                                colors: [.pink, .orange],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 2) {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 18, weight: .bold))

                        Text("Complete")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }

                // Stats
                VStack(spacing: 8) {
                    HStack {
                        Text("Day")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        Text("\(currentDay)")
                            .font(.body)
                            .fontWeight(.semibold)
                    }

                    HStack {
                        Text("Remaining")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        Text("\(daysRemaining)")
                            .font(.body)
                            .fontWeight(.semibold)
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}

// MARK: - Watch Contraction Timer View

struct WatchContractionTimerView: View {
    @State private var isTimingContraction = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var contractionCount = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("Contractions")
                .font(.headline)
                .foregroundColor(.pink)

            // Timer Display
            Text(formatTime(elapsedTime))
                .font(.system(size: 36, weight: .bold, design: .monospaced))
                .foregroundColor(isTimingContraction ? .pink : .primary)

            // Count
            Text("\(contractionCount) tracked")
                .font(.caption)
                .foregroundColor(.secondary)

            // Controls
            Button(action: {
                if isTimingContraction {
                    stopContraction()
                } else {
                    startContraction()
                }
            }) {
                Image(systemName: isTimingContraction ? "stop.circle.fill" : "play.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(isTimingContraction ? .red : .green)
            }
            .buttonStyle(.plain)
        }
        .padding()
    }

    private func startContraction() {
        isTimingContraction = true
        elapsedTime = 0

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
        }
    }

    private func stopContraction() {
        isTimingContraction = false
        timer?.invalidate()
        timer = nil
        contractionCount += 1

        // In a real app, save this to shared storage or sync with iPhone
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Watch Mood Tracker View

struct WatchMoodTrackerView: View {
    let moods = ["😊", "😌", "😰", "😴", "🤢", "💪"]
    let moodLabels = ["Happy", "Calm", "Anxious", "Tired", "Nauseous", "Energetic"]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("How are you?")
                    .font(.headline)
                    .foregroundColor(.pink)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(0..<moods.count, id: \.self) { index in
                        Button(action: {
                            // In a real app, save mood and sync with iPhone
                        }) {
                            VStack(spacing: 4) {
                                Text(moods[index])
                                    .font(.system(size: 32))

                                Text(moodLabels[index])
                                    .font(.caption2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
    }
}
