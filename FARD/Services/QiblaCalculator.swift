//
//  QiblaCalculator.swift
//  FARD
//

import Foundation

/// Works out the direction of the Kaaba from any place, on the device.
nonisolated enum QiblaCalculator {
    private static let kaabaLatitude = 21.4225
    private static let kaabaLongitude = 39.8262

    /// Degrees from true north, clockwise: 0 is north, 90 is east.
    /// This is the shortest path over the globe (the great circle).
    static func bearing(latitude: Double, longitude: Double) -> Double {
        let from = latitude * .pi / 180
        let to = kaabaLatitude * .pi / 180
        let difference = (kaabaLongitude - longitude) * .pi / 180

        let y = sin(difference) * cos(to)
        let x = cos(from) * sin(to) - sin(from) * cos(to) * cos(difference)
        return normalized(atan2(y, x) * 180 / .pi)
    }

    /// The shortest turn from one direction to another, from -180 to 180.
    /// Positive means turn right.
    static func turn(from heading: Double, to target: Double) -> Double {
        let difference = normalized(target - heading)
        return difference > 180 ? difference - 360 : difference
    }

    private static func normalized(_ degrees: Double) -> Double {
        let rest = degrees.truncatingRemainder(dividingBy: 360)
        return rest < 0 ? rest + 360 : rest
    }
}
