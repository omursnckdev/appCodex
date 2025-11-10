import Foundation
import UserNotifications
import FirebaseFirestore

class NotificationService: NSObject, ObservableObject {
    static let shared = NotificationService()

    @Published var isAuthorized = false

    private override init() {
        super.init()
        checkAuthorizationStatus()
    }

    // MARK: - Authorization

    func requestAuthorization() async throws {
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                self.isAuthorized = granted
            }

            if granted {
                await scheduleDailyNotifications()
            }
        } catch {
            throw error
        }
    }

    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    // MARK: - Daily Update Notifications

    func scheduleDailyNotifications() async {
        let center = UNUserNotificationCenter.current()

        // Remove existing notifications
        center.removeAllPendingNotificationRequests()

        // Schedule daily update at 9:00 AM
        var dateComponents = DateComponents()
        dateComponents.hour = 9
        dateComponents.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "Good morning! 🌸"
        content.body = "Check your daily pregnancy update and see how your baby is developing today!"
        content.sound = .default
        content.categoryIdentifier = "DAILY_UPDATE"

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_update", content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error scheduling daily notification: \(error)")
        }
    }

    // MARK: - Week Milestone Notifications

    func scheduleWeekMilestoneNotification(week: Int, date: Date) async {
        let center = UNUserNotificationCenter.current()

        let content = UNMutableNotificationContent()
        content.title = "Week \(week) Milestone! 🎉"
        content.body = "Your pregnancy has reached week \(week)! Open the app to see your baby's development."
        content.sound = .default
        content.categoryIdentifier = "WEEK_MILESTONE"

        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "week_\(week)_milestone", content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error scheduling week milestone notification: \(error)")
        }
    }

    // MARK: - Contraction Timer Reminders

    func scheduleContractionReminder() async {
        let center = UNUserNotificationCenter.current()

        let content = UNMutableNotificationContent()
        content.title = "Track Your Contractions"
        content.body = "Are you experiencing regular contractions? Use the contraction timer to track them."
        content.sound = .default
        content.categoryIdentifier = "CONTRACTION_REMINDER"

        // Trigger notification after 1 hour
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)
        let request = UNNotificationRequest(identifier: "contraction_reminder", content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error scheduling contraction reminder: \(error)")
        }
    }

    // MARK: - Hospital Bag Reminder

    func scheduleHospitalBagReminder(weeksUntilDue: Int) async {
        guard weeksUntilDue <= 4 else { return }

        let center = UNUserNotificationCenter.current()

        let content = UNMutableNotificationContent()
        content.title = "Time to Prepare! 👜"
        content.body = "You're \(weeksUntilDue) weeks away from your due date. Have you packed your hospital bag?"
        content.sound = .default
        content.categoryIdentifier = "HOSPITAL_BAG_REMINDER"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)
        let request = UNNotificationRequest(identifier: "hospital_bag_reminder", content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error scheduling hospital bag reminder: \(error)")
        }
    }

    // MARK: - Mood Tracking Reminder

    func scheduleMoodTrackingReminder() async {
        let center = UNUserNotificationCenter.current()

        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "How are you feeling? 💭"
        content.body = "Take a moment to record your mood and any notes about your day."
        content.sound = .default
        content.categoryIdentifier = "MOOD_REMINDER"

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "mood_reminder", content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error scheduling mood reminder: \(error)")
        }
    }

    // MARK: - Partner Sharing Notifications

    func sendPartnerNotification(message: String) async {
        let center = UNUserNotificationCenter.current()

        let content = UNMutableNotificationContent()
        content.title = "Update from your Partner 💕"
        content.body = message
        content.sound = .default
        content.categoryIdentifier = "PARTNER_UPDATE"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            print("Error sending partner notification: \(error)")
        }
    }

    // MARK: - Cancel Notifications

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func cancelNotification(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
