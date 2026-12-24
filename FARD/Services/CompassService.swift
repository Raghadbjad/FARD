//
//  CompassService.swift
//  FARD
//

import CoreLocation
import Observation
import UIKit

/// Follows the phone's place and the direction it points to,
/// only while the qibla screen is open. Nothing is sent anywhere.
@Observable
final class CompassService: NSObject, CLLocationManagerDelegate {
    /// Direction of the qibla in degrees from north; nil until we know the place.
    private(set) var qibla: Double?
    /// Where the phone points. It keeps counting past 360 (or below 0),
    /// so the dial never spins all the way back when it crosses north.
    private(set) var heading: Double?
    private(set) var isLocationDenied = false
    /// True when the compass needs the figure-8 movement.
    private(set) var needsCalibration = false

    /// The simulator has no compass; the dial then stays with north on top.
    let hasCompass = CLLocationManager.headingAvailable()

    @ObservationIgnored private let manager = CLLocationManager()

    func start() {
        // Until a new place arrives, use the last one saved for prayer times.
        if let saved = AnsweringSettings.location {
            qibla = QiblaCalculator.bearing(latitude: saved.latitude, longitude: saved.longitude)
        }
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        // Setting the delegate makes iOS report the permission status right away.
        manager.delegate = self
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        manager.delegate = nil
    }

    private func handle(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isLocationDenied = false
            // The place is also needed for true north (not magnetic north).
            manager.startUpdatingLocation()
            if hasCompass { manager.startUpdatingHeading() }
        default:
            isLocationDenied = true
        }
    }

    private func headingChanged(to trueHeading: Double, accuracy: Double) {
        needsCalibration = accuracy < 0 || accuracy > 25
        updateOrientation()
        // Negative means true north is not known yet.
        guard trueHeading >= 0 else { return }
        let current = heading ?? trueHeading
        heading = current + QiblaCalculator.turn(from: current, to: trueHeading)
    }

    /// The heading is measured from the top of the screen, so tell iOS
    /// when the phone is held sideways.
    private func updateOrientation() {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        // The screen and the device name "left" and "right" the opposite way.
        let orientation: CLDeviceOrientation = switch scene?.interfaceOrientation {
        case .landscapeLeft: .landscapeRight
        case .landscapeRight: .landscapeLeft
        default: .portrait
        }
        if manager.headingOrientation != orientation { manager.headingOrientation = orientation }
    }

    // iOS calls these on the main thread (where the manager was made),
    // so it is safe to step back onto the main actor.
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated { handle(status) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let place = locations.last?.coordinate else { return }
        let bearing = QiblaCalculator.bearing(latitude: place.latitude, longitude: place.longitude)
        MainActor.assumeIsolated { qibla = bearing }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let trueHeading = newHeading.trueHeading
        let accuracy = newHeading.headingAccuracy
        MainActor.assumeIsolated { headingChanged(to: trueHeading, accuracy: accuracy) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Often temporary; iOS keeps trying, and the last place still shows.
    }
}
