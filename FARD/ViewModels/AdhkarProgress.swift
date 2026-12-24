//
//  AdhkarProgress.swift
//  FARD
//

import Foundation
import Observation

/// Remembers how far the user got in today's adhkar.
/// It is saved on the device and starts again from zero each day.
@Observable
final class AdhkarProgress {
    /// What is written to UserDefaults: the day, and the counts of each set.
    private struct Saved: Codable {
        var day: String
        var counts: [String: [Int]]
    }

    private static let storageKey = "adhkarProgress"

    private var counts: [String: [Int]] = [:]
    @ObservationIgnored private var day = ""
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let calendar: Calendar

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
    }

    /// Loads the saved counts, or clears them when a new day has started.
    /// Called when Home appears and when the app comes back to the front.
    func refresh(on date: Date = .now) {
        let today = dayKey(for: date)
        guard today != day else { return }
        day = today

        if let data = defaults.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode(Saved.self, from: data),
           saved.day == today {
            counts = saved.counts
        } else {
            counts = [:]
        }
    }

    func count(of index: Int, in time: AdhkarTime) -> Int {
        let saved = counts[time.rawValue] ?? []
        // If an update changed the list, the old positions no longer match.
        guard saved.count == AdhkarService.adhkar(for: time).count,
              saved.indices.contains(index) else { return 0 }
        return saved[index]
    }

    func isDone(_ index: Int, in time: AdhkarTime) -> Bool {
        let adhkar = AdhkarService.adhkar(for: time)
        return adhkar.indices.contains(index) && count(of: index, in: time) >= adhkar[index].count
    }

    func doneCount(in time: AdhkarTime) -> Int {
        AdhkarService.adhkar(for: time).indices.filter { isDone($0, in: time) }.count
    }

    /// The first dhikr that is not finished yet; nil when all are done.
    func firstUnfinished(in time: AdhkarTime) -> Int? {
        AdhkarService.adhkar(for: time).indices.first { !isDone($0, in: time) }
    }

    /// Counts one more. It never goes past the needed number.
    func addOne(to index: Int, in time: AdhkarTime) {
        let adhkar = AdhkarService.adhkar(for: time)
        guard adhkar.indices.contains(index), !isDone(index, in: time) else { return }

        var updated = adhkar.indices.map { count(of: $0, in: time) }
        updated[index] += 1
        counts[time.rawValue] = updated
        save()
    }

    /// Starts one set again from zero.
    func restart(_ time: AdhkarTime) {
        counts[time.rawValue] = nil
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(Saved(day: day, counts: counts)) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    /// The day starts at 4 AM, like the greeting on Home. So evening adhkar
    /// read after midnight still belong to the evening before.
    private func dayKey(for date: Date) -> String {
        let shifted = calendar.date(byAdding: .hour, value: -4, to: date) ?? date
        let parts = calendar.dateComponents([.year, .month, .day], from: shifted)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
}
