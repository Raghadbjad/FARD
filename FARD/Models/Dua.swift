//
//  Dua.swift
//  FARD
//

import Foundation
import SwiftData

/// A dua (or a sunnah) the user saved.
///
/// `@Model` turns this class into something SwiftData can store on the device.
/// Rule of the app: we never change `text` by ourselves. Only the user can edit it.
@Model
final class Dua {
    /// The dua text, exactly as the user saved it.
    var text: String

    /// When the dua was first saved. Used to sort the library (newest first).
    var createdAt: Date

    /// Whether the user marked it as a favorite.
    var isFavorite: Bool

    /// The reminder for this dua, or nil if it never had one.
    var reminder: DuaReminder?

    /// The user's collections this dua belongs to (can be several).
    var collections: [DuaCollection] = []

    /// A stable name for this dua's notifications, so we can find and
    /// cancel them later. Created the first time a reminder is set.
    var reminderKey: UUID?

    /// "dua" or "sunnah", stored as plain text. The default value lets
    /// SwiftData give every dua saved before v0.7 the kind "dua".
    var kindValue: String = EntryKind.dua.rawValue

    /// The kind as an enum, which is easier to use in code.
    var kind: EntryKind {
        get { EntryKind(rawValue: kindValue) ?? .dua }
        set { kindValue = newValue.rawValue }
    }

    init(text: String, kind: EntryKind = .dua, createdAt: Date = .now, isFavorite: Bool = false) {
        self.text = text
        self.kindValue = kind.rawValue
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
}
