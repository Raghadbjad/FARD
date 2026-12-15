//
//  SunPosition.swift
//  FARD
//

import Foundation

/// Where the sun is on one day, and when it reaches a given angle.
/// All times here are hours of the day in "sun time" (PrayerTimeCalculator
/// turns them into clock times).
struct SunPosition {
    let julianDay: Double

    /// The sun's declination (how far north or south it is) and the
    /// "equation of time" (how early or late the sun is against the clock).
    private func declinationAndEquation(atHour hour: Double) -> (declination: Double, equation: Double) {
        let days = julianDay + hour / 24 - 2451545.0
        let meanAnomaly = normalized(357.529 + 0.98560028 * days, by: 360)
        let meanLongitude = normalized(280.459 + 0.98564736 * days, by: 360)
        let longitude = normalized(
            meanLongitude + 1.915 * sin(radians(meanAnomaly)) + 0.020 * sin(radians(2 * meanAnomaly)),
            by: 360
        )
        let obliquity = 23.439 - 0.00000036 * days
        let rightAscension = degrees(atan2(cos(radians(obliquity)) * sin(radians(longitude)),
                                           cos(radians(longitude)))) / 15
        let equation = meanLongitude / 15 - normalized(rightAscension, by: 24)
        let declination = degrees(asin(sin(radians(obliquity)) * sin(radians(longitude))))
        return (declination, equation)
    }

    /// The moment the sun is highest (Dhuhr).
    func noon(guess: Double) -> Double {
        normalized(12 - declinationAndEquation(atHour: guess).equation, by: 24)
    }

    /// When the sun is `angle` degrees below the horizon, before or after noon.
    /// nil if it never gets there that day.
    func timeForAngle(_ angle: Double, guess: Double, latitude: Double, beforeNoon: Bool) -> Double? {
        let declination = declinationAndEquation(atHour: guess).declination
        let cosine = (-sin(radians(angle)) - sin(radians(declination)) * sin(radians(latitude)))
            / (cos(radians(declination)) * cos(radians(latitude)))
        guard (-1...1).contains(cosine) else { return nil }
        let hoursFromNoon = degrees(acos(cosine)) / 15
        return noon(guess: guess) + (beforeNoon ? -hoursFromNoon : hoursFromNoon)
    }

    /// Asr: when a thing's shadow is its own length plus its noon shadow.
    func asrTime(guess: Double, latitude: Double) -> Double? {
        let declination = declinationAndEquation(atHour: guess).declination
        let angle = -degrees(atan(1 / (1 + tan(radians(abs(latitude - declination))))))
        return timeForAngle(angle, guess: guess, latitude: latitude, beforeNoon: false)
    }

    private func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private func degrees(_ radians: Double) -> Double { radians * 180 / .pi }

    /// Keeps a value in 0..<range (angles in 0..<360, hours in 0..<24).
    private func normalized(_ value: Double, by range: Double) -> Double {
        let remainder = value.truncatingRemainder(dividingBy: range)
        return remainder < 0 ? remainder + range : remainder
    }
}
