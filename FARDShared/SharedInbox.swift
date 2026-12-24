//
//  SharedInbox.swift
//  FARDShared (used by the app and the share extension)
//

import Foundation

/// One text saved from another app, waiting for FARD to open.
nonisolated struct SharedItem: Codable, Equatable, Sendable {
    let id: UUID
    let text: String
    let isSunnah: Bool
    let createdAt: Date

    init(id: UUID = UUID(), text: String, isSunnah: Bool, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.isSunnah = isSunnah
        self.createdAt = createdAt
    }
}

/// A small folder both the app and the share extension can open (App Group).
///
/// The extension puts each saved text here as its own file. The app moves
/// them into the library the next time it opens. This way only the app
/// ever writes to the database, so the two can never damage it together.
nonisolated enum SharedInbox {
    enum InboxError: Error {
        case noSharedFolder
    }

    /// Must match the App Group in the entitlements of both targets.
    static let appGroupID = "group.com.raghad.fard"

    /// The inbox folder, or nil if the App Group is not set up.
    static var folder: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent("share-inbox", isDirectory: true)
    }

    /// Writes one item. Throws if it could not be saved, so the
    /// extension never says "saved" when it was not.
    static func add(_ item: SharedItem, to folder: URL? = folder) throws {
        guard let folder else { throw InboxError.noSharedFolder }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(item)
        try data.write(to: fileURL(for: item, in: folder), options: .atomic)
    }

    /// The waiting items, oldest first. Files it cannot read are left alone.
    static func items(in folder: URL? = folder) -> [SharedItem] {
        guard let folder,
              let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        else { return [] }
        return files
            .compactMap { try? JSONDecoder().decode(SharedItem.self, from: Data(contentsOf: $0)) }
            .sorted { $0.createdAt < $1.createdAt }
    }

    /// Deletes an item's file after the app saved it in the library.
    static func remove(_ item: SharedItem, from folder: URL? = folder) {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: fileURL(for: item, in: folder))
    }

    private static func fileURL(for item: SharedItem, in folder: URL) -> URL {
        folder.appendingPathComponent("\(item.id.uuidString).json")
    }
}
