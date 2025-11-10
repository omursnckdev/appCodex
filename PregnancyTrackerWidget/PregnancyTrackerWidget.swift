import WidgetKit
import SwiftUI

// MARK: - Widget Entry

struct PregnancyEntry: TimelineEntry {
    let date: Date
    let week: Int
    let day: Int
    let daysRemaining: Int
    let babyName: String?
    let progressPercentage: Double
}

// MARK: - Widget Provider

struct PregnancyProvider: TimelineProvider {
    func placeholder(in context: Context) -> PregnancyEntry {
        PregnancyEntry(
            date: Date(),
            week: 20,
            day: 140,
            daysRemaining: 140,
            babyName: "Baby",
            progressPercentage: 0.5
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PregnancyEntry) -> ()) {
        let entry = PregnancyEntry(
            date: Date(),
            week: 20,
            day: 140,
            daysRemaining: 140,
            babyName: "Baby",
            progressPercentage: 0.5
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // In a real app, you would fetch data from shared container or UserDefaults
        // For now, we'll use mock data
        let currentDate = Date()
        let entry = PregnancyEntry(
            date: currentDate,
            week: 20,
            day: 140,
            daysRemaining: 140,
            babyName: "Baby",
            progressPercentage: 0.5
        )

        // Update every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Small Widget View

struct PregnancyWidgetSmallView: View {
    let entry: PregnancyEntry

    var body: some View {
        VStack(spacing: 8) {
            Text("Week \(entry.week)")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text("Day \(entry.day)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            // Progress Circle
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 4)
                    .frame(width: 50, height: 50)

                Circle()
                    .trim(from: 0, to: entry.progressPercentage)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(entry.progressPercentage * 100))%")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.87, blue: 0.89),
                    Color(red: 1.0, green: 0.92, blue: 0.86)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// MARK: - Medium Widget View

struct PregnancyWidgetMediumView: View {
    let entry: PregnancyEntry

    var body: some View {
        HStack(spacing: 16) {
            // Left side - Week info
            VStack(alignment: .leading, spacing: 8) {
                Text("Week \(entry.week)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Day \(entry.day) of 280")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))

                Spacer()

                Text("\(entry.daysRemaining) days to go")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()

            // Right side - Progress circle
            VStack {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 6)
                        .frame(width: 80, height: 80)

                    Circle()
                        .trim(from: 0, to: entry.progressPercentage)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 2) {
                        Text("\(Int(entry.progressPercentage * 100))%")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)

                        Text("Complete")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                if let babyName = entry.babyName {
                    Text(babyName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.top, 4)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.87, blue: 0.89),
                    Color(red: 1.0, green: 0.92, blue: 0.86)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// MARK: - Large Widget View

struct PregnancyWidgetLargeView: View {
    let entry: PregnancyEntry

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pregnancy Tracker")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))

                    if let babyName = entry.babyName {
                        Text(babyName)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }

                Spacer()

                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.3))
            }

            // Progress info
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Week")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Text("\(entry.week)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Day")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Text("\(entry.day)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }

                // Progress bar
                VStack(spacing: 8) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 8)
                                .cornerRadius(4)

                            Rectangle()
                                .fill(Color.white)
                                .frame(width: geometry.size.width * entry.progressPercentage, height: 8)
                                .cornerRadius(4)
                        }
                    }
                    .frame(height: 8)

                    HStack {
                        Text("\(Int(entry.progressPercentage * 100))% Complete")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))

                        Spacer()

                        Text("\(entry.daysRemaining) days to go")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
            }

            Spacer()

            // Footer
            Text("Open app for more details")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.87, blue: 0.89),
                    Color(red: 1.0, green: 0.92, blue: 0.86)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// MARK: - Widget Configuration

struct PregnancyTrackerWidget: Widget {
    let kind: String = "PregnancyTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PregnancyProvider()) { entry in
            PregnancyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Pregnancy Tracker")
        .description("Track your pregnancy progress at a glance")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Entry View

struct PregnancyWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: PregnancyEntry

    var body: some View {
        switch family {
        case .systemSmall:
            PregnancyWidgetSmallView(entry: entry)
        case .systemMedium:
            PregnancyWidgetMediumView(entry: entry)
        case .systemLarge:
            PregnancyWidgetLargeView(entry: entry)
        default:
            PregnancyWidgetSmallView(entry: entry)
        }
    }
}

// MARK: - Widget Bundle

@main
struct PregnancyTrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        PregnancyTrackerWidget()
    }
}

// MARK: - Preview

struct PregnancyTrackerWidget_Previews: PreviewProvider {
    static var previews: some View {
        let entry = PregnancyEntry(
            date: Date(),
            week: 20,
            day: 140,
            daysRemaining: 140,
            babyName: "Baby",
            progressPercentage: 0.5
        )

        Group {
            PregnancyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemSmall))

            PregnancyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemMedium))

            PregnancyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemLarge))
        }
    }
}
