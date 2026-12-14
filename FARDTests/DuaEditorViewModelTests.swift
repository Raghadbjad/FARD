//
//  DuaEditorViewModelTests.swift
//  FARDTests
//

import Testing
import SwiftData
@testable import FARD

/// Checks that saving never changes the inside of a dua.
@MainActor
struct DuaEditorViewModelTests {

    /// A database that lives only in memory, so tests never touch real data.
    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Dua.self, configurations: configuration)
        return ModelContext(container)
    }

    @Test func emptyTextCannotBeSaved() {
        let viewModel = DuaEditorViewModel(source: .typed)
        viewModel.text = "  \n  "
        #expect(!viewModel.canSave)
    }

    @Test func saveTrimsOnlyTheEnds() throws {
        let context = try makeContext()
        let viewModel = DuaEditorViewModel(source: .pasted)
        viewModel.text = "\n  رَبِّ اشْرَحْ لِي   صَدْرِي  \n"

        viewModel.save(in: context)

        let saved = try context.fetch(FetchDescriptor<Dua>())
        #expect(saved.count == 1)
        // The double space inside the dua is kept exactly as typed.
        #expect(saved.first?.text == "رَبِّ اشْرَحْ لِي   صَدْرِي")
        #expect(saved.first?.source == .pasted)
    }

    @Test func editingUpdatesTheSameDua() throws {
        let context = try makeContext()
        let dua = Dua(text: "old", source: .typed)
        context.insert(dua)

        let viewModel = DuaEditorViewModel(editing: dua)
        viewModel.text = "new"
        viewModel.save(in: context)

        let saved = try context.fetch(FetchDescriptor<Dua>())
        #expect(saved.count == 1)
        #expect(saved.first?.text == "new")
    }
}
