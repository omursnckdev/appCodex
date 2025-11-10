import Foundation
import PDFKit
import UIKit

class PDFExportService: ObservableObject {
    @Published var isExporting = false
    @Published var errorMessage: String?

    static let shared = PDFExportService()

    private init() {}

    // MARK: - Export Pregnancy Journal

    func exportPregnancyJournal(
        pregnancy: Pregnancy,
        user: User,
        moodEntries: [MoodEntry],
        contractionSessions: [ContractionSession]
    ) async -> URL? {
        await MainActor.run {
            isExporting = true
        }

        let pdfData = await createPregnancyJournalPDF(
            pregnancy: pregnancy,
            user: user,
            moodEntries: moodEntries,
            contractionSessions: contractionSessions
        )

        guard let data = pdfData else {
            await MainActor.run {
                errorMessage = "Failed to create PDF"
                isExporting = false
            }
            return nil
        }

        // Save to temporary directory
        let fileName = "PregnancyJournal_\(Date().timeIntervalSince1970).pdf"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: tempURL)
            await MainActor.run {
                isExporting = false
            }
            return tempURL
        } catch {
            await MainActor.run {
                errorMessage = "Failed to save PDF: \(error.localizedDescription)"
                isExporting = false
            }
            return nil
        }
    }

    // MARK: - Create PDF

    private func createPregnancyJournalPDF(
        pregnancy: Pregnancy,
        user: User,
        moodEntries: [MoodEntry],
        contractionSessions: [ContractionSession]
    ) async -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Pregnancy Tracker",
            kCGPDFContextAuthor: user.name,
            kCGPDFContextTitle: "Pregnancy Journal"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth = 8.5 * 72.0 // US Letter width in points
        let pageHeight = 11.0 * 72.0 // US Letter height in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { (context) in
            // Page 1: Cover Page
            context.beginPage()
            drawCoverPage(in: pageRect, pregnancy: pregnancy, user: user)

            // Page 2: Overview
            context.beginPage()
            drawOverviewPage(in: pageRect, pregnancy: pregnancy, user: user)

            // Page 3+: Mood Tracker Summary
            if !moodEntries.isEmpty {
                context.beginPage()
                drawMoodTrackerPage(in: pageRect, moodEntries: moodEntries)
            }

            // Additional pages: Contraction Sessions
            if !contractionSessions.isEmpty {
                context.beginPage()
                drawContractionSessionsPage(in: pageRect, sessions: contractionSessions)
            }

            // Final page: Statistics
            context.beginPage()
            drawStatisticsPage(in: pageRect, pregnancy: pregnancy, moodEntries: moodEntries)
        }

        return data
    }

    // MARK: - Draw Cover Page

    private func drawCoverPage(in rect: CGRect, pregnancy: Pregnancy, user: User) {
        let margin: CGFloat = 50

        // Background gradient
        let context = UIGraphicsGetCurrentContext()!
        let colors = [
            UIColor(red: 0.98, green: 0.87, blue: 0.89, alpha: 1.0).cgColor,
            UIColor(red: 1.0, green: 0.92, blue: 0.86, alpha: 1.0).cgColor
        ]
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 0), end: CGPoint(x: rect.width, y: rect.height), options: [])

        // Title
        let titleText = "My Pregnancy Journal"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 48, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        let titleSize = titleText.size(withAttributes: titleAttributes)
        let titleRect = CGRect(
            x: (rect.width - titleSize.width) / 2,
            y: rect.height / 3,
            width: titleSize.width,
            height: titleSize.height
        )
        titleText.draw(in: titleRect, withAttributes: titleAttributes)

        // Name
        let nameText = user.name
        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 32, weight: .medium),
            .foregroundColor: UIColor.white.withAlphaComponent(0.9)
        ]
        let nameSize = nameText.size(withAttributes: nameAttributes)
        let nameRect = CGRect(
            x: (rect.width - nameSize.width) / 2,
            y: titleRect.maxY + 40,
            width: nameSize.width,
            height: nameSize.height
        )
        nameText.draw(in: nameRect, withAttributes: nameAttributes)

        // Due Date
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dueDateText = "Due Date: \(dateFormatter.string(from: pregnancy.dueDate))"
        let dueDateAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24),
            .foregroundColor: UIColor.white.withAlphaComponent(0.8)
        ]
        let dueDateSize = dueDateText.size(withAttributes: dueDateAttributes)
        let dueDateRect = CGRect(
            x: (rect.width - dueDateSize.width) / 2,
            y: nameRect.maxY + 30,
            width: dueDateSize.width,
            height: dueDateSize.height
        )
        dueDateText.draw(in: dueDateRect, withAttributes: dueDateAttributes)

        // Footer
        let footerText = "Created with love 💕"
        let footerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18),
            .foregroundColor: UIColor.white.withAlphaComponent(0.7)
        ]
        let footerSize = footerText.size(withAttributes: footerAttributes)
        let footerRect = CGRect(
            x: (rect.width - footerSize.width) / 2,
            y: rect.height - margin - footerSize.height,
            width: footerSize.width,
            height: footerSize.height
        )
        footerText.draw(in: footerRect, withAttributes: footerAttributes)
    }

    // MARK: - Draw Overview Page

    private func drawOverviewPage(in rect: CGRect, pregnancy: Pregnancy, user: User) {
        let margin: CGFloat = 50
        var yPosition: CGFloat = margin

        // Title
        let titleText = "Pregnancy Overview"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]
        let titleSize = titleText.size(withAttributes: titleAttributes)
        titleText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
        yPosition += titleSize.height + 40

        // Key Information
        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long

        let info = [
            "Start Date: \(dateFormatter.string(from: pregnancy.startDate))",
            "Due Date: \(dateFormatter.string(from: pregnancy.dueDate))",
            "Current Week: Week \(pregnancy.currentWeek)",
            "Days Pregnant: \(pregnancy.currentDay)",
            "Days Remaining: \(pregnancy.daysRemaining)",
            "Baby Name: \(pregnancy.babyName ?? "Not yet chosen")",
            "Gender: \(pregnancy.babyGender?.rawValue ?? "Surprise")"
        ]

        for line in info {
            line.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 30
        }

        // Progress Bar
        yPosition += 40
        let progressBarRect = CGRect(x: margin, y: yPosition, width: rect.width - 2 * margin, height: 30)
        drawProgressBar(in: progressBarRect, progress: pregnancy.progressPercentage)
        yPosition += 60

        // Progress Text
        let progressText = String(format: "%.1f%% Complete", pregnancy.progressPercentage * 100)
        let progressAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20, weight: .semibold),
            .foregroundColor: UIColor(red: 0.98, green: 0.87, blue: 0.89, alpha: 1.0)
        ]
        progressText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: progressAttributes)
    }

    // MARK: - Draw Mood Tracker Page

    private func drawMoodTrackerPage(in rect: CGRect, moodEntries: [MoodEntry]) {
        let margin: CGFloat = 50
        var yPosition: CGFloat = margin

        // Title
        let titleText = "Mood Tracker Summary"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]
        let titleSize = titleText.size(withAttributes: titleAttributes)
        titleText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
        yPosition += titleSize.height + 40

        // Mood Statistics
        let moodCounts = Dictionary(grouping: moodEntries, by: { $0.mood })
            .mapValues { $0.count }

        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]

        for (mood, count) in moodCounts.sorted(by: { $0.value > $1.value }) {
            let text = "\(mood): \(count) entries"
            text.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 30
        }

        // Recent Entries
        yPosition += 40
        let recentText = "Recent Mood Entries"
        let recentAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .semibold),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]
        recentText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: recentAttributes)
        yPosition += 40

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium

        for entry in moodEntries.prefix(10) {
            let entryText = "\(dateFormatter.string(from: entry.date)) - \(entry.mood)"
            entryText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 25

            if let notes = entry.notes, !notes.isEmpty {
                let notesText = "  \(notes)"
                let notesRect = CGRect(x: margin, y: yPosition, width: rect.width - 2 * margin, height: 50)
                notesText.draw(in: notesRect, withAttributes: bodyAttributes)
                yPosition += 50
            }

            yPosition += 10
        }
    }

    // MARK: - Draw Contraction Sessions Page

    private func drawContractionSessionsPage(in rect: CGRect, sessions: [ContractionSession]) {
        let margin: CGFloat = 50
        var yPosition: CGFloat = margin

        // Title
        let titleText = "Contraction Sessions"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]
        titleText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
        yPosition += 80

        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        for session in sessions.prefix(5) {
            let sessionText = "Session: \(dateFormatter.string(from: session.startTime))"
            sessionText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
            yPosition += 30

            let contractionCountText = "Total Contractions: \(session.contractions.count)"
            contractionCountText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 25

            if let avgFreq = session.averageFrequency {
                let freqText = String(format: "Average Frequency: %.0f seconds", avgFreq)
                freqText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
                yPosition += 25
            }

            if let avgDur = session.averageDuration {
                let durText = String(format: "Average Duration: %.0f seconds", avgDur)
                durText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
                yPosition += 25
            }

            yPosition += 30
        }
    }

    // MARK: - Draw Statistics Page

    private func drawStatisticsPage(in rect: CGRect, pregnancy: Pregnancy, moodEntries: [MoodEntry]) {
        let margin: CGFloat = 50
        var yPosition: CGFloat = margin

        // Title
        let titleText = "Journey Statistics"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]
        titleText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
        yPosition += 80

        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18),
            .foregroundColor: UIColor(red: 0.3, green: 0.25, blue: 0.28, alpha: 1.0)
        ]

        let stats = [
            "Total Weeks: \(pregnancy.currentWeek)",
            "Total Days: \(pregnancy.currentDay)",
            "Total Mood Entries: \(moodEntries.count)",
            "Weeks Remaining: \(pregnancy.weeksRemaining)",
            "Days Remaining: \(pregnancy.daysRemaining)"
        ]

        for stat in stats {
            stat.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 35
        }
    }

    // MARK: - Helper Methods

    private func drawProgressBar(in rect: CGRect, progress: Double) {
        let context = UIGraphicsGetCurrentContext()!

        // Background
        context.setFillColor(UIColor(red: 0.97, green: 0.96, blue: 0.95, alpha: 1.0).cgColor)
        context.fill(rect)

        // Progress
        let progressRect = CGRect(
            x: rect.origin.x,
            y: rect.origin.y,
            width: rect.width * progress,
            height: rect.height
        )

        let colors = [
            UIColor(red: 0.98, green: 0.87, blue: 0.89, alpha: 1.0).cgColor,
            UIColor(red: 1.0, green: 0.92, blue: 0.86, alpha: 1.0).cgColor
        ]
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!
        context.saveGState()
        context.clip(to: progressRect)
        context.drawLinearGradient(
            gradient,
            start: CGPoint(x: rect.origin.x, y: rect.origin.y),
            end: CGPoint(x: rect.maxX, y: rect.origin.y),
            options: []
        )
        context.restoreGState()
    }
}
