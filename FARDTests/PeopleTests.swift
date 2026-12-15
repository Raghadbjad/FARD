//
//  PeopleTests.swift
//  FARDTests
//

import Testing
import Foundation
import SwiftData
@testable import FARD

/// Checks the "in my duas" list: saving and reminders.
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

    @Test func remindersIncludePickedPeople() {
        let mother = Person(name: "أمي", intention: "الشفاء")
        mother.answeringTimes = [.adhan]
        let friend = Person(name: "صديقتي")
        friend.answeringTimes = [.fridayHour]

        let texts = AnsweringTimeScheduler.textsByTime(duas: [], people: [mother, friend])
        #expect(texts[.adhan]?.count == 1)
        #expect(texts[.adhan]?.first?.contains("أمي") == true)
        // String(localized:) wraps the name in invisible direction marks
        // (U+2068 / U+2069), so we remove them before comparing.
        let fridayTexts = texts[.fridayHour]?.map { $0.filter { $0 != "\u{2068}" && $0 != "\u{2069}" } }
        #expect(fridayTexts == ["ادعُ لـ صديقتي"])
        #expect(texts[.lastThird] == nil)
    }
}
