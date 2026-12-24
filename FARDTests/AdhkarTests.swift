//
//  AdhkarTests.swift
//  FARDTests
//

import Testing
import Foundation
@testable import FARD

/// Checks the adhkar file and the daily progress.
@MainActor
struct AdhkarTests {

    private let calendar = Calendar(identifier: .gregorian)

    private func date(day: Int, hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? .now
    }

    /// A separate empty storage for each test, so the real progress is not touched.
    private func makeDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "AdhkarTests-\(UUID().uuidString)"))
    }

    private func makeProgress(_ defaults: UserDefaults, on date: Date) -> AdhkarProgress {
        let progress = AdhkarProgress(defaults: defaults, calendar: calendar)
        progress.refresh(on: date)
        return progress
    }

    @Test func fileHasBothSets() {
        #expect(AdhkarService.adhkar(for: .morning).count == 24)
        #expect(AdhkarService.adhkar(for: .evening).count == 23)
    }

    /// Only Quran texts have a title, and a narrator is never written under them.
    @Test func quranHasNoNarrator() {
        for dhikr in AdhkarTime.allCases.flatMap(AdhkarService.adhkar) where dhikr.title != nil {
            #expect(dhikr.source?.contains("رواه") != true)
        }
    }

    @Test func noDhikrIsRepeatedInTheSameSet() {
        for time in AdhkarTime.allCases {
            let texts = AdhkarService.adhkar(for: time).map(\.text)
            #expect(Set(texts).count == texts.count)
        }
    }

    @Test func eachSurahIsOnItsOwn() {
        for time in AdhkarTime.allCases {
            let surahs = AdhkarService.adhkar(for: time).filter { $0.title?.hasPrefix("سورة") == true }
            #expect(surahs.count == 3)
            #expect(surahs.allSatisfy { $0.count == 3 })
        }
    }

    @Test func progressFromAnOlderListIsIgnored() throws {
        let defaults = try makeDefaults()
        let old = #"{"day":"2026-12-14","counts":{"morning":[1,1]}}"#
        defaults.set(Data(old.utf8), forKey: "adhkarProgress")

        let progress = makeProgress(defaults, on: date(day: 14, hour: 6))
        #expect(progress.doneCount(in: .morning) == 0)
    }

    @Test func everyDhikrIsComplete() {
        for dhikr in AdhkarTime.allCases.flatMap(AdhkarService.adhkar) {
            #expect(!dhikr.text.isEmpty)
            #expect(dhikr.source?.isEmpty != true)
            #expect(dhikr.count >= 1)
            // More than once must also be written in words.
            #expect((dhikr.count > 1) == (dhikr.countNote != nil))
        }
    }

    @Test func countStopsAtTheNeededNumber() throws {
        let progress = makeProgress(try makeDefaults(), on: date(day: 14, hour: 6))
        progress.addOne(to: 0, in: .morning)
        progress.addOne(to: 0, in: .morning)

        #expect(progress.count(of: 0, in: .morning) == 1)
        #expect(progress.isDone(0, in: .morning))
        #expect(progress.firstUnfinished(in: .morning) == 1)
        // The evening has its own progress.
        #expect(progress.doneCount(in: .evening) == 0)
    }

    @Test func progressIsKeptDuringTheDay() throws {
        let defaults = try makeDefaults()
        makeProgress(defaults, on: date(day: 14, hour: 6)).addOne(to: 0, in: .morning)

        let later = makeProgress(defaults, on: date(day: 14, hour: 20))
        #expect(later.doneCount(in: .morning) == 1)
    }

    @Test func newDayStartsAtFourInTheMorning() throws {
        let defaults = try makeDefaults()
        let progress = makeProgress(defaults, on: date(day: 14, hour: 20))
        progress.addOne(to: 0, in: .evening)

        progress.refresh(on: date(day: 15, hour: 1))
        #expect(progress.doneCount(in: .evening) == 1)

        progress.refresh(on: date(day: 15, hour: 5))
        #expect(progress.doneCount(in: .evening) == 0)
    }

    @Test func restartClearsOnlyOneSet() throws {
        let progress = makeProgress(try makeDefaults(), on: date(day: 14, hour: 6))
        progress.addOne(to: 0, in: .morning)
        progress.addOne(to: 0, in: .evening)
        progress.restart(.morning)

        #expect(progress.doneCount(in: .morning) == 0)
        #expect(progress.doneCount(in: .evening) == 1)
    }
}
