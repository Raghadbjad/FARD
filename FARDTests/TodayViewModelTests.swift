//
//  TodayViewModelTests.swift
//  FARDTests
//

import Testing
import Foundation
@testable import FARD

/// Checks the daily dua pick and the next reminder.
@MainActor
struct TodayViewModelTests {

    private let calendar = Calendar(identifier: .gregorian)

    private func makeDuas(_ count: Int) -> [Dua] {
        (0..<count).map { index in
            Dua(text: "dua \(index)", createdAt: Date(timeIntervalSince1970: Double(index) * 60))
        }
    }

    private func date(day: Int, hour: Int = 9) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? .now
    }

    @Test func noDuasMeansNoDailyDua() {
        #expect(TodayViewModel.dailyDua(from: [], on: .now, calendar: calendar) == nil)
    }

    @Test func sameDayGivesSameDua() {
        let duas = makeDuas(10)
        let morning = TodayViewModel.dailyDua(from: duas, on: date(day: 14, hour: 6), calendar: calendar)
        let night = TodayViewModel.dailyDua(from: duas, on: date(day: 14, hour: 23), calendar: calendar)
        #expect(morning?.text == night?.text)
    }

    @Test func pickChangesAcrossDays() {
        let duas = makeDuas(10)
        let picks = (1...14).compactMap {
            TodayViewModel.dailyDua(from: duas, on: date(day: $0), calendar: calendar)?.text
        }
        // Over two weeks the pick should not be the same dua every day.
        #expect(Set(picks).count > 1)
    }

    @Test func nextReminderIsTheEarliest() {
        let early = Dua(text: "early")
        early.reminder = DuaReminder(hour: 10, minute: 0, weekdays: DuaReminder.allWeekdays, isOn: true)
        let late = Dua(text: "late")
        late.reminder = DuaReminder(hour: 20, minute: 0, weekdays: DuaReminder.allWeekdays, isOn: true)
        let off = Dua(text: "off")
        off.reminder = DuaReminder(hour: 9, minute: 30, weekdays: DuaReminder.allWeekdays, isOn: false)

        let next = TodayViewModel.nextReminder(from: [late, off, early], after: date(day: 14, hour: 9), calendar: calendar)

        #expect(next?.dua.text == "early")
        #expect(calendar.component(.hour, from: next?.date ?? .now) == 10)
    }

    @Test func greetingChangesAtNoon() {
        #expect(TodayViewModel.isMorning(date(day: 14, hour: 6), calendar: calendar))
        #expect(TodayViewModel.isMorning(date(day: 14, hour: 11), calendar: calendar))
        #expect(!TodayViewModel.isMorning(date(day: 14, hour: 12), calendar: calendar))
        #expect(!TodayViewModel.isMorning(date(day: 14, hour: 22), calendar: calendar))
        #expect(!TodayViewModel.isMorning(date(day: 14, hour: 1), calendar: calendar))
    }
}
