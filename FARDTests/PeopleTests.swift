//
//  PeopleTests.swift
//  FARDTests
//

import Testing
import Foundation
import SwiftData
@testable import FARD

/// Checks the "people I pray for" list: saving, sorting and reminders.
@MainActor
struct PeopleTests {

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Dua.self, DuaCollection.self, Person.self,
                                           configurations: configuration)
        return ModelContext(container)
    }

    @Test func savesTrimmedNameAndNeedsOne() throws {
        let context = try makeContext()
        let viewModel = PersonEditorViewModel()
        viewModel.name = "   "
        #expect(viewModel.save(in: context) == nil)

        viewModel.name = "  أمي "
        viewModel.intention = " الشفاء "
        viewModel.answeringTimes = [.lastThird]
        let person = try #require(viewModel.save(in: context))
        #expect(person.name == "أمي")
        #expect(person.intention == "الشفاء")
        #expect(person.answeringTimes == [.lastThird])
        #expect(try context.fetch(FetchDescriptor<Person>()).count == 1)
    }

    @Test func markPrayedCountsAndSetsDate() {
        let person = Person(name: "أبي")
        let date = Date(timeIntervalSince1970: 1_000)
        person.markPrayed(at: date)
        person.markPrayed(at: date)
        #expect(person.prayedCount == 2)
        #expect(person.lastPrayedAt == date)
    }

    @Test func longestWaitComesFirstAndAnsweredApart() {
        let never = Person(name: "never")
        let old = Person(name: "old")
        old.markPrayed(at: Date(timeIntervalSince1970: 100))
        let recent = Person(name: "recent")
        recent.markPrayed(at: Date(timeIntervalSince1970: 900))
        let done = Person(name: "done")
        done.answeredAt = .now

        let praying = PeopleViewModel.praying([recent, done, old, never])
        #expect(praying.map(\.name) == ["never", "old", "recent"])
        #expect(PeopleViewModel.answered([recent, done]).map(\.name) == ["done"])
    }

    @Test func remindersIncludePeopleButNotAnswered() {
        let mother = Person(name: "أمي", intention: "الشفاء")
        mother.answeringTimes = [.adhan]
        let friend = Person(name: "صديقتي")
        friend.answeringTimes = [.adhan]
        friend.answeredAt = .now

        let texts = AnsweringTimeScheduler.textsByTime(duas: [], people: [mother, friend])
        #expect(texts[.adhan]?.count == 1)
        #expect(texts[.adhan]?.first?.contains("أمي") == true)
        #expect(texts[.lastThird] == nil)
    }
}
