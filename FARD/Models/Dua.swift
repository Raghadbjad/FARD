//
//  Dua.swift
//  FARD
//

import Foundation
import SwiftData

/// A dua the user saved.
///
/// `@Model` turns this class into something SwiftData can store on the device.
/// Rule of the app: we never change `text` by ourselves. Only the user can edit it.
/// On purpose there are no categories or tags.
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

    init(text: String, createdAt: Date = .now, isFavorite: Bool = false) {
        self.text = text
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
}
