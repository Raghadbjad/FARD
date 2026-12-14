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

    /// How the dua was added (typed or pasted). Later: screenshot and link.
    var source: DuaSource

    init(text: String, source: DuaSource, createdAt: Date = .now, isFavorite: Bool = false) {
        self.text = text
        self.source = source
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
}

/// Where a dua came from. Stored as text in the database (the raw value),
/// so do not rename the cases after the app is released.
enum DuaSource: String, Codable {
    case typed
    case pasted
}
