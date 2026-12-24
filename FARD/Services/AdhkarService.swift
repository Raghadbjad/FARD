//
//  AdhkarService.swift
//  FARD
//

import Foundation

/// Reads the adhkar texts that ship inside the app.
enum AdhkarService {
    /// `static let` runs only once, so the file is read one time.
    private static let all: [String: [Dhikr]] = load()

    static func adhkar(for time: AdhkarTime) -> [Dhikr] {
        all[time.rawValue] ?? []
    }

    private static func load() -> [String: [Dhikr]] {
        guard let url = Bundle.main.url(forResource: "adhkar", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [Dhikr]].self, from: data)
        else {
            // Stops only debug builds, so a broken file is noticed early.
            assertionFailure("adhkar.json is missing or not valid")
            return [:]
        }
        return decoded
    }
}
