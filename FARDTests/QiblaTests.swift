//
//  QiblaTests.swift
//  FARDTests
//

import Testing
@testable import FARD

/// Checks the qibla direction and the shortest turn.
@MainActor
struct QiblaTests {

    @Test(arguments: [
        // Places around the Kaaba, so the answer is easy to know.
        (31.4225, 39.8262, 180.0), // straight north of it: face south
        (11.4225, 39.8262, 0.0)    // straight south of it: face north
    ])
    func simplePlaces(latitude: Double, longitude: Double, expected: Double) {
        let bearing = QiblaCalculator.bearing(latitude: latitude, longitude: longitude)
        #expect(abs(QiblaCalculator.turn(from: bearing, to: expected)) < 0.01)
    }

    @Test func knownCities() {
        let kuwait = QiblaCalculator.bearing(latitude: 29.3759, longitude: 47.9774)
        #expect(abs(kuwait - 224.6) < 0.5)
        let london = QiblaCalculator.bearing(latitude: 51.5074, longitude: -0.1278)
        #expect(abs(london - 119.0) < 0.5)
    }

    @Test func turnTakesTheShortWay() {
        #expect(QiblaCalculator.turn(from: 350, to: 10) == 20)
        #expect(QiblaCalculator.turn(from: 10, to: 350) == -20)
        // The heading can keep counting past 360.
        #expect(QiblaCalculator.turn(from: 730, to: 20) == 10)
    }
}
