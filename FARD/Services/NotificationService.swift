//
//  NotificationService.swift
//  FARD
//

import Foundation
import UserNotifications

/// Asks for notification permission and schedules each dua's reminder.
/// Everything is local: notifications are scheduled on the phone itself.
enum NotificationService {
    private static var center: UNUserNotificationCenter { .current() }

    /// Asks for permission the first time; after that just reports the answer.
    /// Returns true when the app is allowed to show notifications.
    static func requestPermissionIfNeeded() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined:
            let granted = try? await center.requestAuthorization(options: [.alert, .sound])
            return granted ?? false
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    /// Replaces the scheduled notifications of a dua with its current reminder.
    /// Call it after the dua text or its reminder changes.
    static func updateReminder(for dua: Dua) async {
        guard let key = dua.reminderKey else { return }
        cancelReminder(key: key)

        guard let reminder = dua.reminder, reminder.isOn else { return }

        let content = UNMutableNotificationContent()
        // The notification shows the dua itself, exactly as saved.
        content.body = dua.text
        content.sound = .default

        for (index, components) in triggerComponents(for: reminder).enumerated() {
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: identifier(key: key, index: index),
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    /// Removes every scheduled notification of a dua (e.g. when it is deleted).
    static func cancelReminder(key: UUID) {
        // A reminder has at most 7 notifications (one per weekday).
        let identifiers = (0..<7).map { identifier(key: key, index: $0) }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    /// The times a reminder should fire.
    /// Every day: one trigger with only the time.
    /// Some days: one trigger per chosen weekday.
    static func triggerComponents(for reminder: DuaReminder) -> [DateComponents] {
        if reminder.isEveryDay {
            return [DateComponents(hour: reminder.hour, minute: reminder.minute)]
        }
        return reminder.weekdays.sorted().map { weekday in
            DateComponents(hour: reminder.hour, minute: reminder.minute, weekday: weekday)
        }
    }

    private static func identifier(key: UUID, index: Int) -> String {
        "\(key.uuidString)-\(index)"
    }
}
