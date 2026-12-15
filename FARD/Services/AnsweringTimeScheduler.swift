//
//  AnsweringTimeScheduler.swift
//  FARD
//

import Foundation
import UserNotifications

/// Works out when the answering-time reminders fire, and schedules them.
///
/// Prayer times change every day, so we cannot use one repeating
/// notification. Instead we schedule the next few days, and schedule
/// again each time the app opens.
enum AnsweringTimeScheduler {
    /// How many days ahead we schedule. Kept small because iOS allows
    /// only 64 waiting notifications per app (dua reminders count too).
    static let daysAhead = 4
    private static let idPrefix = "answering-"

    /// Every reminder moment for the chosen times, after `now`, in order.
    static func alerts(for times: Set<AnsweringTime>, from now: Date, days: Int,
                       latitude: Double, longitude: Double,
                       method: CalculationMethod, calendar: Calendar) -> [AnsweringAlert] {
        var result: [AnsweringAlert] = []
        for offset in 0..<days {
            guard
                let day = calendar.date(byAdding: .day, value: offset, to: now),
                let nextDay = calendar.date(byAdding: .day, value: 1, to: day),
                let today = PrayerTimeCalculator.times(on: day, latitude: latitude, longitude: longitude,
                                                       method: method, calendar: calendar),
                let tomorrow = PrayerTimeCalculator.times(on: nextDay, latitude: latitude, longitude: longitude,
                                                          method: method, calendar: calendar)
            else { continue }

            if times.contains(.lastThird) {
                // The night runs from Maghrib to the next Fajr; its last third starts here.
                let night = tomorrow.fajr.timeIntervalSince(today.maghrib)
                result.append(AnsweringAlert(time: .lastThird, date: tomorrow.fajr.addingTimeInterval(-night / 3)))
            }
            if times.contains(.adhan) {
                result += today.adhans.map { AnsweringAlert(time: .adhan, date: $0) }
            }
            // In the Gregorian calendar, weekday 6 is Friday.
            if times.contains(.fridayHour) && calendar.component(.weekday, from: day) == 6 {
                result.append(AnsweringAlert(time: .fridayHour, date: today.maghrib.addingTimeInterval(-3600)))
            }
        }
        return result.filter { $0.date > now }.sorted { $0.date < $1.date }
    }

    /// Replaces all answering-time notifications using the saved settings.
    /// Each notification shows one of the user's own duas, picked at random.
    static func reschedule(duaTexts: [String], now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let oldIDs = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: oldIDs)

        guard let location = AnsweringSettings.location else { return }
        let calendar = Calendar.current
        let upcoming = alerts(
            for: AnsweringSettings.activeTimes, from: now, days: daysAhead,
            latitude: location.latitude, longitude: location.longitude,
            method: .forRegion(Locale.current.region?.identifier), calendar: calendar
        )

        for (index, alert) in upcoming.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = String(localized: alert.time.titleKey)
            // The user's own dua, exactly as saved; never a text we made up.
            content.body = duaTexts.randomElement() ?? String(localized: "answering.defaultBody")
            content.sound = .default

            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: alert.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            try? await center.add(UNNotificationRequest(
                identifier: "\(idPrefix)\(index)", content: content, trigger: trigger
            ))
        }
    }
}
