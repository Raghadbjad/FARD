//
//  SharedInboxTests.swift
//  FARDTests
//

import Foundation
import SwiftData
import Testing
@testable import FARD

/// Checks that a text saved from another app reaches the library once, unchanged.
@MainActor
struct SharedInboxTests {
    /// A new empty folder for each test, so the real inbox is never touched.
    private let folder = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Dua.self, configurations: configuration)
        return ModelContext(container)
    }

    @Test func itemsComeBackOldestFirst() throws {
        let newer = SharedItem(text: "placeholder 2", isSunnah: true, createdAt: Date(timeIntervalSince1970: 200))
        let older = SharedItem(text: "placeholder 1", isSunnah: false, createdAt: Date(timeIntervalSince1970: 100))
        try SharedInbox.add(newer, to: folder)
        try SharedInbox.add(older, to: folder)
        #expect(SharedInbox.items(in: folder) == [older, newer])
    }

    @Test func importKeepsTheTextAndEmptiesTheInbox() throws {
        let context = try makeContext()
        let text = "نَصٌّ  تجريبي\nسطر ثانٍ"
        try SharedInbox.add(SharedItem(text: text, isSunnah: false), to: folder)
        try SharedInbox.add(SharedItem(text: "placeholder", isSunnah: true), to: folder)

        SharedInboxImporter.importAll(into: context, from: folder)

        let saved = try context.fetch(FetchDescriptor<Dua>())
        #expect(saved.count == 2)
        #expect(saved.first { $0.kind == .dua }?.text == text)
        #expect(saved.first { $0.kind == .sunnah }?.text == "placeholder")
        #expect(SharedInbox.items(in: folder).isEmpty)
    }

    @Test func sameItemIsNotAddedTwice() throws {
        let context = try makeContext()
        let item = SharedItem(text: "placeholder", isSunnah: false)
        try SharedInbox.add(item, to: folder)
        SharedInboxImporter.importAll(into: context, from: folder)
        // The file is back, as if the app closed before deleting it.
        try SharedInbox.add(item, to: folder)
        SharedInboxImporter.importAll(into: context, from: folder)

        #expect(try context.fetchCount(FetchDescriptor<Dua>()) == 1)
        #expect(SharedInbox.items(in: folder).isEmpty)
    }
}
