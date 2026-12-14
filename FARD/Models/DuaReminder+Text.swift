//
//  DuaReminder+Text.swift
//  FARD
//

import Foundation

/// Turns a reminder into the text shown on screen, e.g. "١٢:٠٠ م" and "كل يوم".
extension DuaReminder {
    /// A Gregorian calendar in Arabic, so day and time names come out in Arabic.
    static var arabicCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ar")
        return calendar
    }

    /// The reminder time as a Date (today at that hour), for pickers and formatting.
    func timeAsDate(calendar: Calendar = arabicCalendar) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    /// "١٢:٠٠ م" style text.
    var timeText: String {
        timeAsDate().formatted(
            Date.FormatStyle(date: .omitted, time: .shortened).locale(Locale(identifier: "ar"))
        )
    }

    /// "كل يوم", or the chosen days in week order, e.g. "الأحد، الجمعة".
    func daysText(calendar: Calendar = arabicCalendar) -> String {
        if isEveryDay {
            return String(localized: "reminder.everyDay")
        }
        // weekdaySymbols starts at Sunday, which is weekday 1.
        let names = weekdays.sorted().map { calendar.weekdaySymbols[$0 - 1] }
        return names.joined(separator: "، ")
    }
}
