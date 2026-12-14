//
//  DuaReminder.swift
//  FARD
//

import Foundation

/// A daily or weekly reminder for one dua, like an alarm.
/// It is saved inside the dua (SwiftData can store a Codable struct).
struct DuaReminder: Codable, Equatable {
    var hour: Int
    var minute: Int

    /// Days to repeat on, using Apple's numbering: 1 = Sunday ... 7 = Saturday.
    var weekdays: Set<Int>

    /// Turned off reminders keep their time and days, so turning them
    /// back on restores the same settings.
    var isOn: Bool

    static let allWeekdays: Set<Int> = Set(1...7)

    var isEveryDay: Bool { weekdays == Self.allWeekdays }

    /// A new reminder starts at 12:00, every day.
    static let standard = DuaReminder(hour: 12, minute: 0, weekdays: allWeekdays, isOn: true)
}
