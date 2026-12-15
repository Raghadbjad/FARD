//
//  AnsweringTime.swift
//  FARD
//

import Foundation

/// The times when a dua is hoped to be answered, which the user can
/// turn on as reminders. Each one is on or off, saved on the device.
enum AnsweringTime: String, CaseIterable, Identifiable {
    /// The last third of the night (from Maghrib to the next Fajr).
    case lastThird
    /// Between the adhan and the iqama: a reminder at each adhan.
    case adhan
    /// The last hour before Maghrib on Friday.
    case fridayHour

    var id: String { rawValue }

    /// Where the on/off choice is saved (UserDefaults, on the device).
    var settingsKey: String { "answeringTime.\(rawValue)" }

    /// The switch title, also used as the notification title.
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

/// The user's choices and last known place, kept in UserDefaults.
/// Nothing here leaves the phone.
enum AnsweringSettings {
    private static let defaults = UserDefaults.standard

    static func isOn(_ time: AnsweringTime) -> Bool {
        defaults.bool(forKey: time.settingsKey)
    }

    static func set(_ time: AnsweringTime, isOn: Bool) {
        defaults.set(isOn, forKey: time.settingsKey)
    }

    /// The times that are switched on.
    static var activeTimes: Set<AnsweringTime> {
        Set(AnsweringTime.allCases.filter { isOn($0) })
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
