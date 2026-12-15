//
//  PrayerTimeTests.swift
//  FARDTests
//

import Testing
import Foundation
@testable import FARD

/// Checks the prayer times against known timetables, and the
/// answering-time reminders built from them.
@MainActor
struct PrayerTimeTests {

    /// A calendar fixed to UTC+3 (Gulf time), so tests give the same result anywhere.
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 3 * 3600) ?? .current
        return calendar
    }

    private func date(_ day: Int, hour: Int = 0, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? .now
    }

    /// True when two times are at most 2 minutes apart.
    private func isClose(_ time: Date, to expected: Date) -> Bool {
        abs(time.timeIntervalSince(expected)) <= 120
    }

    @Test func riyadhUmmAlQura() throws {
        let times = try #require(PrayerTimeCalculator.times(
            on: date(15), latitude: 24.7136, longitude: 46.6753, method: .ummAlQura, calendar: calendar
        ))
        #expect(isClose(times.fajr, to: date(15, hour: 5, minute: 6)))
        #expect(isClose(times.dhuhr, to: date(15, hour: 11, minute: 48)))
        #expect(isClose(times.asr, to: date(15, hour: 14, minute: 47)))
        #expect(isClose(times.maghrib, to: date(15, hour: 17, minute: 7)))
        // Umm al-Qura: Isha is 90 minutes after Maghrib.
        #expect(times.isha.timeIntervalSince(times.maghrib) == 90 * 60)
    }

    @Test func kuwaitMethod() throws {
        let times = try #require(PrayerTimeCalculator.times(
            on: date(15), latitude: 29.3759, longitude: 47.9774, method: .kuwait, calendar: calendar
        ))
        #expect(isClose(times.fajr, to: date(15, hour: 5, minute: 10)))
        #expect(isClose(times.maghrib, to: date(15, hour: 16, minute: 51)))
        #expect(isClose(times.isha, to: date(15, hour: 18, minute: 14)))
    }

    @Test func methodFollowsRegion() {
        #expect(CalculationMethod.forRegion("SA") == .ummAlQura)
        #expect(CalculationMethod.forRegion("KW") == .kuwait)
        #expect(CalculationMethod.forRegion(nil) == .muslimWorldLeague)
    }

    @Test func lastThirdIsBetweenMaghribAndFajr() throws {
        let alerts = AnsweringTimeScheduler.alerts(
            for: [.lastThird], from: date(15, hour: 12), days: 1,
            latitude: 29.3759, longitude: 47.9774, method: .kuwait, calendar: calendar
        )
        let lastThird = try #require(alerts.first?.date)
        // Night 16:51 to 5:10 is about 12h19m, so the last third starts near 1:03.
        #expect(isClose(lastThird, to: date(16, hour: 1, minute: 3)))
    }

    @Test func adhanGivesFiveAlertsADay() {
        let alerts = AnsweringTimeScheduler.alerts(
            for: [.adhan], from: date(15), days: 2,
            latitude: 29.3759, longitude: 47.9774, method: .kuwait, calendar: calendar
        )
        #expect(alerts.count == 10)
    }

    @Test func fridayHourOnlyOnFriday() throws {
        // 15 December 2026 is a Tuesday; the next Friday is the 18th.
        let alerts = AnsweringTimeScheduler.alerts(
            for: [.fridayHour], from: date(15), days: 7,
            latitude: 29.3759, longitude: 47.9774, method: .kuwait, calendar: calendar
        )
        #expect(alerts.count == 1)
        let friday = try #require(alerts.first?.date)
        #expect(calendar.component(.weekday, from: friday) == 6)
        #expect(calendar.component(.day, from: friday) == 18)
    }

    @Test func answeringTimesAreSavedPerDua() {
        let dua = Dua(text: "dua")
        dua.answeringTimes = [.fridayHour, .lastThird]
        // Saved in a fixed order, whatever order they were picked in.
        #expect(dua.answeringTimeValues == ["lastThird", "fridayHour"])
        #expect(dua.answeringTimes == [.lastThird, .fridayHour])
    }

    @Test func eachTimeGetsOnlyItsOwnDuas() {
        let night = Dua(text: "night")
        night.answeringTimes = [.lastThird]
        let both = Dua(text: "both")
        both.answeringTimes = [.lastThird, .adhan]
        let sunnah = Dua(text: "sunnah", kind: .sunnah)
        sunnah.answeringTimes = [.adhan]

        let byTime = AnsweringTimeScheduler.duaTextsByTime([night, both, sunnah, Dua(text: "none")])

        #expect(byTime[.lastThird] == ["night", "both"])
        // Sunnahs are not sent at answering times.
        #expect(byTime[.adhan] == ["both"])
        #expect(byTime[.fridayHour] == nil)
    }
}
