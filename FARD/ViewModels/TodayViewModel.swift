//
//  TodayViewModel.swift
//  FARD
//

import Foundation

/// The logic behind the Today screen: which dua to show today,
/// and which reminder comes next.
enum TodayViewModel {
    /// Picks one saved dua for the given day. The same day always gives the
    /// same dua, so it stays the whole day and changes the next day.
    /// (Adding or deleting duas can change today's pick.)
    static func dailyDua(from duas: [Dua], on date: Date, calendar: Calendar = .current) -> Dua? {
        guard !duas.isEmpty else { return nil }

        // A fixed order, so the pick does not depend on how the list was sorted.
        // Two duas saved at the same moment are ordered by their text.
        let ordered = duas.sorted { first, second in
            first.createdAt == second.createdAt
                ? first.text < second.text
                : first.createdAt < second.createdAt
        }
        let index = Int(dayHash(dayNumber(of: date, calendar: calendar)) % UInt64(ordered.count))
        return ordered[index]
    }

    /// The dua whose reminder fires next, and when.
    static func nextReminder(from duas: [Dua], after date: Date, calendar: Calendar = .current) -> (dua: Dua, date: Date)? {
        var best: (dua: Dua, date: Date)?

        for dua in duas {
            guard let reminder = dua.reminder, reminder.isOn else { continue }
            for components in NotificationService.triggerComponents(for: reminder) {
                guard let fireDate = calendar.nextDate(
                    after: date, matching: components, matchingPolicy: .nextTime
                ) else { continue }
                if best == nil || fireDate < (best?.date ?? fireDate) {
                    best = (dua, fireDate)
                }
            }
        }
        return best
    }

    /// Morning is from 4 AM to noon; it picks "Good morning" or "Good evening".
    /// After midnight it is still "evening" until 4 AM.
    static func isMorning(_ date: Date, calendar: Calendar = .current) -> Bool {
        (4..<12).contains(calendar.component(.hour, from: date))
    }

    /// Counts days from a fixed date, so each calendar day has its own number.
    private static func dayNumber(of date: Date, calendar: Calendar) -> Int {
        let start = calendar.startOfDay(for: date)
        let reference = calendar.startOfDay(for: Date(timeIntervalSince1970: 0))
        return calendar.dateComponents([.day], from: reference, to: start).day ?? 0
    }

    /// Turns a day number into a well-mixed number, so the daily pick
    /// jumps around the library instead of walking through it in order.
    private static func dayHash(_ day: Int) -> UInt64 {
        var value = UInt64(bitPattern: Int64(day)) &+ 0x9E37_79B9_7F4A_7C15
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}
