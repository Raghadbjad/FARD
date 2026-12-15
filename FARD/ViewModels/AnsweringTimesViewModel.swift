//
//  AnsweringTimesViewModel.swift
//  FARD
//

import Foundation
import Observation
// Needed for the location's `coordinate`, `latitude` and `longitude`.
import CoreLocation

/// The logic behind the "answering times" switches on the Reminders screen.
@Observable
final class AnsweringTimesViewModel {
    /// Which switches are on. Saved to the device on every change.
    private(set) var states: [AnsweringTime: Bool] = [:]

    /// True after the user refused the location (we can't calculate times).
    var isLocationDenied = false

    init() {
        for time in AnsweringTime.allCases {
            states[time] = AnsweringSettings.isOn(time)
        }
    }

    func isOn(_ time: AnsweringTime) -> Bool {
        states[time] ?? false
    }

    /// Turns a switch on or off, gets the place when needed, then schedules.
    func set(_ time: AnsweringTime, isOn: Bool, duaTexts: [String]) async {
        states[time] = isOn
        AnsweringSettings.set(time, isOn: isOn)

        if isOn {
            // Ask for the place each time a switch is turned on, so a trip
            // to another city is picked up. Keep the old place if this fails.
            if let location = await LocationService().currentLocation() {
                AnsweringSettings.location = (location.coordinate.latitude, location.coordinate.longitude)
                isLocationDenied = false
            } else if AnsweringSettings.location == nil {
                // No place at all: the times can't be calculated, so turn it back off.
                isLocationDenied = true
                states[time] = false
                AnsweringSettings.set(time, isOn: false)
                return
            }
            _ = await NotificationService.requestPermissionIfNeeded()
        }
        await AnsweringTimeScheduler.reschedule(duaTexts: duaTexts)
    }

    /// When the next reminder of this kind fires, to show under its switch.
    func nextDate(of time: AnsweringTime, now: Date = .now) -> Date? {
        guard let location = AnsweringSettings.location else { return nil }
        return AnsweringTimeScheduler.alerts(
            for: [time], from: now, days: 8,
            latitude: location.latitude, longitude: location.longitude,
            method: .forRegion(Locale.current.region?.identifier), calendar: .current
        ).first?.date
    }

    /// Called when the app opens: update the place (only if already allowed,
    /// so no question pops up) and schedule the next days again.
    static func refresh(duaTexts: [String]) async {
        guard !AnsweringSettings.activeTimes.isEmpty else { return }
        if LocationService.isAllowed, let location = await LocationService().currentLocation() {
            AnsweringSettings.location = (location.coordinate.latitude, location.coordinate.longitude)
        }
        await AnsweringTimeScheduler.reschedule(duaTexts: duaTexts)
    }
}
