//
//  PrayerTimeCalculator.swift
//  FARD
//

import Foundation

/// Calculates prayer times from the sun's position, all on the device.
///
/// This is the common astronomical method (as on praytimes.org):
/// find where the sun is on that day, then the moment it reaches the
/// angle each prayer needs. Asr uses one shadow length (the majority view).
enum PrayerTimeCalculator {
    /// The times for one calendar day at a place, or nil if the sun never
    /// reaches the needed angle there (only near the poles).
    static func times(on date: Date, latitude: Double, longitude: Double,
                      method: CalculationMethod, calendar: Calendar) -> PrayerTimes? {
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = day.year, let month = day.month, let dayNumber = day.day else { return nil }

        let sun = SunPosition(julianDay: julianDay(year: year, month: month, day: dayNumber) - longitude / (15 * 24))

        // Each function returns hours of the day in "sun time"; we convert below.
        guard
            let fajr = sun.timeForAngle(method.fajrAngle, guess: 5, latitude: latitude, beforeNoon: true),
            let sunrise = sun.timeForAngle(0.833, guess: 6, latitude: latitude, beforeNoon: true),
            let asr = sun.asrTime(guess: 13, latitude: latitude),
            let maghrib = sun.timeForAngle(0.833, guess: 18, latitude: latitude, beforeNoon: false)
        else { return nil }
        let dhuhr = sun.noon(guess: 12)

        var isha = maghrib + (method.ishaMinutesAfterMaghrib ?? 0) / 60
        if let ishaAngle = method.ishaAngle {
            guard let byAngle = sun.timeForAngle(ishaAngle, guess: 18, latitude: latitude, beforeNoon: false)
            else { return nil }
            isha = byAngle
        }

        // From sun time to the clock time of the phone's time zone.
        let startOfDay = calendar.startOfDay(for: date)
        let zoneHours = Double(calendar.timeZone.secondsFromGMT(for: startOfDay)) / 3600
        func clock(_ hours: Double) -> Date {
            let local = hours + zoneHours - longitude / 15
            return startOfDay.addingTimeInterval((local * 3600).rounded())
        }
        return PrayerTimes(
            fajr: clock(fajr), sunrise: clock(sunrise), dhuhr: clock(dhuhr),
            asr: clock(asr), maghrib: clock(maghrib), isha: clock(isha)
        )
    }

    /// Days counted from a fixed date long ago, the usual way astronomers count.
    static func julianDay(year: Int, month: Int, day: Int) -> Double {
        var year = year
        var month = month
        if month <= 2 {
            year -= 1
            month += 12
        }
        let century = year / 100
        let correction = 2 - century + century / 4
        return (365.25 * Double(year + 4716)).rounded(.down)
            + (30.6001 * Double(month + 1)).rounded(.down)
            + Double(day + correction) - 1524.5
    }
}
