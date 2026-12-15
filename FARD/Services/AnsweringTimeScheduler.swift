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
    /// Our share of the 64: the rest is left for the daily dua reminders.
    static let maxNotifications = 40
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

    /// Replaces all answering-time notifications.
    /// At each moment, every dua the user picked for that time gets its own
    /// notification with its text, exactly as saved. Nothing is random.
    /// People picked for that time get a "Pray for <name>" notification.
    static func reschedule(duas: [Dua], people: [Person], now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let oldIDs = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: oldIDs)

        let textsByTime = textsByTime(duas: duas, people: people)
        let isStartAlertOn = AnsweringSettings.isLastThirdAlertOn
        guard let location = AnsweringSettings.location, !textsByTime.isEmpty || isStartAlertOn else { return }

        var neededTimes = Set(textsByTime.keys)
        if isStartAlertOn { neededTimes.insert(.lastThird) }

        let calendar = Calendar.current
        func upcoming(days: Int) -> [AnsweringAlert] {
            alerts(for: neededTimes, from: now, days: days,
                   latitude: location.latitude, longitude: location.longitude,
                   method: .forRegion(Locale.current.region?.identifier), calendar: calendar)
        }
        func count(_ alerts: [AnsweringAlert]) -> Int {
            alerts.reduce(0) { total, alert in
                let startAlert = isStartAlertOn && alert.time == .lastThird ? 1 : 0
                return total + (textsByTime[alert.time]?.count ?? 0) + startAlert
            }
        }

        // With many duas, schedule fewer days so we stay under the iOS limit.
        var days = daysAhead
        var moments = upcoming(days: days)
        while days > 1 && count(moments) > maxNotifications {
            days -= 1
            moments = upcoming(days: days)
        }

        var index = 0
        for moment in moments {
            // The start alert has a title only; the dua alerts show the dua.
            var bodies = textsByTime[moment.time] ?? []
            if isStartAlertOn && moment.time == .lastThird { bodies.insert("", at: 0) }

            for text in bodies where index < maxNotifications {
                let content = UNMutableNotificationContent()
                let title: String.LocalizationValue = text.isEmpty ? "answering.lastThirdStarted" : moment.time.titleKey
                content.title = String(localized: title)
                content.body = text
                content.sound = .default

                let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: moment.date)
                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                try? await center.add(UNNotificationRequest(
                    identifier: "\(idPrefix)\(index)", content: content, trigger: trigger
                ))
                index += 1
            }
        }
    }

    /// For each answering time, the texts of the duas the user picked for it.
    static func duaTextsByTime(_ duas: [Dua]) -> [AnsweringTime: [String]] {
        var result: [AnsweringTime: [String]] = [:]
        for dua in duas where dua.kind == .dua {
            for time in dua.answeringTimes {
                result[time, default: []].append(dua.text)
            }
        }
        return result
    }
}
