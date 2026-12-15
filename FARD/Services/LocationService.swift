//
//  LocationService.swift
//  FARD
//

import CoreLocation

/// Gets the phone's place once, to calculate prayer times.
/// The place is kept on the device only (see AnsweringSettings).
final class LocationService: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    /// Asks for permission if needed, then returns the current place,
    /// or nil if the user said no or the place could not be found.
    func currentLocation() async -> CLLocation? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            // A rough place (about 1 km) is plenty for prayer times.
            manager.desiredAccuracy = kCLLocationAccuracyKilometer
            // Setting the delegate makes iOS report the permission status right away.
            manager.delegate = self
        }
    }

    private func handle(_ status: CLAuthorizationStatus) {
        // Only act while someone is waiting for a place.
        guard continuation != nil else { return }
        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            finish(with: nil)
        }
    }

    /// True when the user already allowed the location, so asking again shows nothing.
    static var isAllowed: Bool {
        let status = CLLocationManager().authorizationStatus
        return status == .authorizedWhenInUse || status == .authorizedAlways
    }

    private func finish(with location: CLLocation?) {
        continuation?.resume(returning: location)
        continuation = nil
    }

    // iOS calls these on the main thread (where the manager was made),
    // so it is safe to step back onto the main actor.
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated { handle(status) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        MainActor.assumeIsolated { finish(with: location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated { finish(with: nil) }
    }
}
