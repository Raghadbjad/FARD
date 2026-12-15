//
//  AnsweringTime.swift
//  FARD
//

import Foundation

/// The times when a dua is hoped to be answered. The user picks, for
/// each dua, which of these times should remind them of it.
enum AnsweringTime: String, CaseIterable, Identifiable {
    /// The last third of the night (from Maghrib to the next Fajr).
    case lastThird
    /// Between the adhan and the iqama: a reminder at each adhan.
    case adhan
    /// The last hour before Maghrib on Friday.
    case fridayHour

    var id: String { rawValue }

    /// The name of the time, also used as the notification title.
    var titleKey: String.LocalizationValue {
        switch self {
        case .lastThird: "answering.lastThird"
        case .adhan: "answering.adhan"
        case .fridayHour: "answering.fridayHour"
        }
    }
}

/// One reminder at one moment, e.g. "last third" tonight at 2:40.
struct AnsweringAlert: Equatable {
    let time: AnsweringTime
    let date: Date
}

/// The last known place of the phone, kept in UserDefaults.
/// It never leaves the phone.
enum AnsweringSettings {
    private static let defaults = UserDefaults.standard

    /// The separate "the last third has started" alert (no dua in it).
    static var isLastThirdAlertOn: Bool {
        get { defaults.bool(forKey: "lastThirdAlert") }
        set { defaults.set(newValue, forKey: "lastThirdAlert") }
    }

    /// The last place we got from the phone, or nil if we never asked.
    static var location: (latitude: Double, longitude: Double)? {
        get {
            guard defaults.object(forKey: "location.latitude") != nil else { return nil }
            return (defaults.double(forKey: "location.latitude"), defaults.double(forKey: "location.longitude"))
        }
        set {
            defaults.set(newValue?.latitude, forKey: "location.latitude")
            defaults.set(newValue?.longitude, forKey: "location.longitude")
        }
    }
}
