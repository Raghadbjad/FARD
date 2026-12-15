//
//  PrayerTimes.swift
//  FARD
//

import Foundation

/// The five prayer times of one day (and sunrise), as real dates.
struct PrayerTimes: Equatable {
    let fajr: Date
    let sunrise: Date
    let dhuhr: Date
    let asr: Date
    let maghrib: Date
    let isha: Date

    /// The five adhan times, in order (sunrise is not a prayer).
    var adhans: [Date] { [fajr, dhuhr, asr, maghrib, isha] }
}

/// A way of calculating Fajr and Isha. Countries use different angles.
struct CalculationMethod: Equatable {
    /// How far the sun is below the horizon at Fajr, in degrees.
    let fajrAngle: Double
    /// Isha by angle (degrees), or by minutes after Maghrib.
    let ishaAngle: Double?
    let ishaMinutesAfterMaghrib: Double?

    /// Saudi Arabia (Umm al-Qura): Fajr 18.5°, Isha 90 minutes after Maghrib.
    static let ummAlQura = CalculationMethod(fajrAngle: 18.5, ishaAngle: nil, ishaMinutesAfterMaghrib: 90)
    /// Kuwait: Fajr 18°, Isha 17.5°.
    static let kuwait = CalculationMethod(fajrAngle: 18, ishaAngle: 17.5, ishaMinutesAfterMaghrib: nil)
    /// Muslim World League, used when the country is not listed: Fajr 18°, Isha 17°.
    static let muslimWorldLeague = CalculationMethod(fajrAngle: 18, ishaAngle: 17, ishaMinutesAfterMaghrib: nil)

    /// Picks the method from the phone's region setting (no extra permission needed).
    static func forRegion(_ regionCode: String?) -> CalculationMethod {
        switch regionCode {
        case "SA": return .ummAlQura
        case "KW": return .kuwait
        default: return .muslimWorldLeague
        }
    }
}
