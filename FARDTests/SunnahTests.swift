//
//  SunnahTests.swift
//  FARDTests
//

import Testing
import Foundation
import SwiftData
@testable import FARD

/// Checks that sunnahs are saved as sunnahs, and old duas stay duas.
@MainActor
struct SunnahTests {

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Dua.self, configurations: configuration)
        return ModelContext(container)
    }

    @Test func newEntriesAreDuasByDefault() {
        #expect(Dua(text: "dua").kind == .dua)
    }

    @Test func unknownKindIsTreatedAsDua() {
        let dua = Dua(text: "dua")
        dua.kindValue = "something else"
        #expect(dua.kind == .dua)
    }

    @Test func editorSavesASunnah() throws {
        let context = try makeContext()
        let viewModel = DuaEditorViewModel(kind: .sunnah)
        viewModel.text = "sunnah"

        viewModel.save(in: context)

        let saved = try context.fetch(FetchDescriptor<Dua>())
        #expect(saved.first?.kind == .sunnah)
        #expect(saved.first?.kindValue == "sunnah")
    }

    @Test func editingASunnahKeepsItASunnah() throws {
        let context = try makeContext()
        let sunnah = Dua(text: "old", kind: .sunnah)
        context.insert(sunnah)

        let viewModel = DuaEditorViewModel(editing: sunnah)
        viewModel.text = "new"
        viewModel.save(in: context)

        #expect(sunnah.kind == .sunnah)
        #expect(sunnah.text == "new")
    }
}
