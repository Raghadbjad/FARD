//
//  AnsweringTimesViewModel.swift
//  FARD
//

import Foundation
// Needed for `coordinate` (latitude and longitude) of a location.
import CoreLocation
import Observation
import SwiftData

/// Gets the phone's place for the answering times, and tells when each comes next.
@Observable
final class AnsweringTimesViewModel {
    /// True after the user refused the location (we can't calculate times).
    var isLocationDenied = false

    /// Updates the saved place. Asks for permission the first time.
    /// Returns false if there is no place at all (so times can't be calculated).
    func updateLocation() async -> Bool {
        if let location = await LocationService().currentLocation() {
            AnsweringSettings.location = (location.coordinate.latitude, location.coordinate.longitude)
            isLocationDenied = false
            return true
        }
        // Keep using the old place if we had one.
        isLocationDenied = AnsweringSettings.location == nil
        return !isLocationDenied
    }

    /// When the next reminder of this kind fires, or nil without a place.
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
    static func refresh(in context: ModelContext) async {
        let duas = (try? context.fetch(FetchDescriptor<Dua>())) ?? []
        let people = (try? context.fetch(FetchDescriptor<Person>())) ?? []
        let isAnythingOn = AnsweringSettings.isLastThirdAlertOn
            || !AnsweringTimeScheduler.textsByTime(duas: duas, people: people).isEmpty
        guard isAnythingOn else { return }
        if LocationService.isAllowed, let location = await LocationService().currentLocation() {
            AnsweringSettings.location = (location.coordinate.latitude, location.coordinate.longitude)
        }
        await AnsweringTimeScheduler.reschedule(duas: duas, people: people)
    }
}
