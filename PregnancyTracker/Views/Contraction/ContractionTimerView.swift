import SwiftUI

struct ContractionTimerView: View {
    @StateObject private var viewModel = ContractionViewModel()
    @State private var showSessionHistory = false
    @State private var showHospitalAlert = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Header
                    VStack(spacing: Theme.Spacing.small) {
                        Text("Contraction Timer")
                            .font(Theme.Fonts.title1)
                            .foregroundColor(Theme.Colors.textPrimary)

                        Text("Track your contractions to help determine when to go to the hospital")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)

                    // Current Timer
                    if viewModel.isTimingContraction {
                        currentTimerCard
                    }

                    // Timer Controls
                    timerControls

                    // Session Stats
                    if viewModel.currentSession != nil && !viewModel.contractions.isEmpty {
                        sessionStatsCard
                    }

                    // Contractions List
                    if !viewModel.contractions.isEmpty {
                        contractionsListCard
                    }

                    // Hospital Alert
                    if viewModel.shouldShowHospitalAlert {
                        hospitalAlertCard
                    }

                    // Info Card
                    infoCard
                }
                .padding()
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSessionHistory = true }) {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $showSessionHistory) {
                SessionHistoryView(viewModel: viewModel)
            }
        }
    }

    // MARK: - Current Timer Card

    private var currentTimerCard: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Text("Current Contraction")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textSecondary)

            Text(viewModel.currentDurationString)
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary)

            // Pulsing animation
            Circle()
                .fill(Theme.Colors.primaryPink.opacity(0.3))
                .frame(width: 100, height: 100)
                .overlay(
                    Circle()
                        .stroke(Theme.Colors.primaryPink, lineWidth: 2)
                )
                .scaleEffect(viewModel.isTimingContraction ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: viewModel.isTimingContraction)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .cardStyle()
    }

    // MARK: - Timer Controls

    private var timerControls: some View {
        VStack(spacing: Theme.Spacing.medium) {
            if viewModel.currentSession == nil {
                Button(action: {
                    viewModel.startSession()
                }) {
                    Label("Start Tracking Session", systemImage: "play.circle.fill")
                        .primaryButtonStyle()
                }
            } else {
                HStack(spacing: Theme.Spacing.medium) {
                    if !viewModel.isTimingContraction {
                        Button(action: {
                            viewModel.startContraction()
                        }) {
                            Label("Start", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                                .primaryButtonStyle()
                        }
                    } else {
                        Button(action: {
                            viewModel.stopContraction()
                        }) {
                            Label("Stop", systemImage: "stop.fill")
                                .frame(maxWidth: .infinity)
                                .font(Theme.Fonts.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Theme.Colors.error)
                                .cornerRadius(Theme.CornerRadius.medium)
                        }
                    }
                }

                Button(action: {
                    Task {
                        await viewModel.endSession()
                    }
                }) {
                    Text("End Session")
                        .secondaryButtonStyle()
                }
            }
        }
    }

    // MARK: - Session Stats Card

    private var sessionStatsCard: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Text("Session Statistics")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            HStack(spacing: Theme.Spacing.large) {
                StatView(
                    title: "Contractions",
                    value: "\(viewModel.contractions.count)",
                    icon: "waveform.path.ecg"
                )

                Divider()

                StatView(
                    title: "Avg Frequency",
                    value: viewModel.averageFrequencyString,
                    icon: "timer"
                )

                Divider()

                StatView(
                    title: "Avg Duration",
                    value: viewModel.averageDurationString,
                    icon: "clock"
                )
            }
        }
        .padding()
        .cardStyle()
    }

    // MARK: - Contractions List Card

    private var contractionsListCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text("Contractions History")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            ForEach(viewModel.contractions.reversed()) { contraction in
                ContractionRowView(contraction: contraction) {
                    viewModel.deleteContraction(contraction)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    // MARK: - Hospital Alert Card

    private var hospitalAlertCard: some View {
        HStack(spacing: Theme.Spacing.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title)
                .foregroundColor(Theme.Colors.warning)

            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Text("Time to Go!")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("Your contractions follow the 5-1-1 pattern. Consider heading to the hospital.")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding()
        .background(Theme.Colors.warning.opacity(0.1))
        .cornerRadius(Theme.CornerRadius.medium)
    }

    // MARK: - Info Card

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text("5-1-1 Rule")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            Text("Go to the hospital when contractions are:")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)

            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                InfoRowView(icon: "timer", text: "5 minutes apart")
                InfoRowView(icon: "clock", text: "Lasting 1 minute each")
                InfoRowView(icon: "hourglass", text: "Continuing for 1 hour")
            }

            Text("Always consult with your healthcare provider for personalized guidance.")
                .font(Theme.Fonts.footnote)
                .foregroundColor(Theme.Colors.textTertiary)
                .italic()
        }
        .padding()
        .cardStyle()
    }
}

// MARK: - Supporting Views

struct StatView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Theme.Colors.primaryPink)

            Text(value)
                .font(Theme.Fonts.title3)
                .foregroundColor(Theme.Colors.textPrimary)

            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ContractionRowView: View {
    let contraction: Contraction
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                Text(contraction.startTime, style: .time)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("Duration: \(contraction.durationString)")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(Theme.Colors.error)
            }
        }
        .padding(.vertical, Theme.Spacing.small)
    }
}

struct InfoRowView: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.small) {
            Image(systemName: icon)
                .foregroundColor(Theme.Colors.primaryPink)
                .frame(width: 20)

            Text(text)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
}

struct SessionHistoryView: View {
    @ObservedObject var viewModel: ContractionViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.medium) {
                    ForEach(viewModel.allSessions) { session in
                        SessionCardView(session: session)
                    }
                }
                .padding()
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle("Session History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadSessions()
            }
        }
    }
}

struct SessionCardView: View {
    let session: ContractionSession

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack {
                Text(session.startTime, style: .date)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                Text("\(session.contractions.count) contractions")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            if let avgFreq = session.averageFrequency, let avgDur = session.averageDuration {
                HStack(spacing: Theme.Spacing.large) {
                    VStack(alignment: .leading) {
                        Text("Avg Frequency")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(formatTime(avgFreq))
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }

                    VStack(alignment: .leading) {
                        Text("Avg Duration")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(formatTime(avgDur))
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
