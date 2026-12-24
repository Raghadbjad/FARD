//
//  AdhkarReminderService.swift
//  FARD
//

import Foundation
import UserNotifications

/// The daily reminders for the morning and evening adhkar.
/// The choices are saved in UserDefaults, on the device only.
enum AdhkarReminderService {
    private static let idPrefix = "adhkar-"

    static func isOn(_ time: AdhkarTime, defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: "adhkarReminder.\(time.rawValue).isOn")
    }

    /// The chosen hour and minute. Before the user picks: 6:00 and 17:00.
    static func clock(for time: AdhkarTime, defaults: UserDefaults = .standard) -> DateComponents {
        let fallback = time == .morning ? 6 * 60 : 17 * 60
        let minutes = defaults.object(forKey: minutesKey(time)) as? Int ?? fallback
        return DateComponents(hour: minutes / 60, minute: minutes % 60)
    }

    static func save(isOn: Bool, clock: DateComponents, for time: AdhkarTime, defaults: UserDefaults = .standard) {
        defaults.set(isOn, forKey: "adhkarReminder.\(time.rawValue).isOn")
        defaults.set((clock.hour ?? 0) * 60 + (clock.minute ?? 0), forKey: minutesKey(time))
    }

    /// Replaces the waiting notification with the current choice.
    /// One repeating notification is enough, because the time is fixed.
    static func reschedule(_ time: AdhkarTime) async {
        let center = UNUserNotificationCenter.current()
        let identifier = idPrefix + time.rawValue
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard isOn(time) else { return }

        let content = UNMutableNotificationContent()
        content.title = String(localized: time == .morning ? "adhkar.morning" : "adhkar.evening")
        content.body = String(localized: "adhkar.reminder.body")
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: clock(for: time), repeats: true)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    /// Which adhkar a tapped notification belongs to; nil for other reminders.
    static func time(fromNotification identifier: String) -> AdhkarTime? {
        guard identifier.hasPrefix(idPrefix) else { return nil }
        return AdhkarTime(rawValue: String(identifier.dropFirst(idPrefix.count)))
    }

    private static func minutesKey(_ time: AdhkarTime) -> String {
        "adhkarReminder.\(time.rawValue).minutes"
    }
}
