import Foundation
import UserNotifications

// This helper schedules one local reminder at 9 AM on a task's due date and cancels it by ID.
@MainActor
enum TaskNotificationManager {
    static func scheduleReminder(id: String, title: String, dueDate: Date) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        let isAuthorized: Bool
        if settings.authorizationStatus == .notDetermined {
            do {
                isAuthorized = try await center.requestAuthorization(
                    options: [.alert, .sound, .badge]
                )
            } catch {
                print("Notification permission request failed: \(error.localizedDescription)")
                return
            }
        } else {
            isAuthorized = settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
        }

        guard isAuthorized else { return }

        var dateComponents = Calendar.current.dateComponents(
            [.year, .month, .day],
            from: dueDate
        )
        dateComponents.hour = 9
        dateComponents.minute = 0

        guard let reminderDate = Calendar.current.date(from: dateComponents),
              reminderDate > .now else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Task due"
        content.body = title
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: id,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {
            print("Could not schedule task reminder: \(error.localizedDescription)")
        }
    }

    static func cancelReminder(id: String?) {
        guard let id else { return }

        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [id])
    }
}
