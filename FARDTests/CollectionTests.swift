//
//  CollectionTests.swift
//  FARDTests
//

import Testing
import SwiftData
@testable import FARD

/// Checks collections: saving, filtering and suggested names.
@MainActor
struct CollectionTests {

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Dua.self, DuaCollection.self, configurations: configuration)
        return ModelContext(container)
    }

    @Test func duaCanBeInSeveralCollections() throws {
        let context = try makeContext()
        let family = DuaCollection(name: "family")
        let work = DuaCollection(name: "work")
        context.insert(family)
        context.insert(work)

        let viewModel = DuaEditorViewModel()
        viewModel.text = "dua"
        viewModel.toggle(family)
        viewModel.toggle(work)
        let saved = viewModel.save(in: context)

        #expect(saved?.collections.count == 2)
        #expect(family.duas.count == 1)
        #expect(work.duas.count == 1)
    }

    @Test func toggleTwiceRemovesTheCollection() throws {
        let context = try makeContext()
        let family = DuaCollection(name: "family")
        context.insert(family)

        let viewModel = DuaEditorViewModel()
        viewModel.toggle(family)
        viewModel.toggle(family)

        #expect(!viewModel.isSelected(family))
    }

    @Test func collectionFilterShowsOnlyItsDuas() throws {
        let context = try makeContext()
        let family = DuaCollection(name: "family")
        let inFamily = Dua(text: "in")
        let notInFamily = Dua(text: "out")
        context.insert(family)
        context.insert(inFamily)
        context.insert(notInFamily)
        inFamily.collections = [family]

        let viewModel = LibraryViewModel()
        viewModel.filter = .collection(family.persistentModelID)
        let visible = viewModel.visibleDuas(from: [inFamily, notInFamily])

        #expect(visible.map(\.text) == ["in"])
    }

    @Test func suggestionsSkipNamesAlreadyUsed() {
        let allSuggestions = DuaCollection.suggestedNames(excluding: [])
        let firstName = allSuggestions.first ?? ""
        let remaining = DuaCollection.suggestedNames(excluding: [DuaCollection(name: firstName)])

        #expect(remaining.count == allSuggestions.count - 1)
        #expect(!remaining.contains(firstName))
    }
}
