//
//  DuaCollection.swift
//  FARD
//

import Foundation
import SwiftData

/// A group of duas the user named, e.g. "duas for my family".
/// One dua can be in many collections, and a collection holds many duas.
@Model
final class DuaCollection {
    var name: String
    var createdAt: Date

    /// The duas in this collection. `inverse` links it to `Dua.collections`,
    /// so adding on one side also shows on the other.
    @Relationship(inverse: \Dua.collections)
    var duas: [Dua] = []

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
    }

    /// Ready-made names offered to the user. These are only names;
    /// the user can also type any name they like.
    static let suggestedNameKeys: [String.LocalizationValue] = [
        "collections.suggestion.family",
        "collections.suggestion.provision",
        "collections.suggestion.healing",
        "collections.suggestion.children",
        "collections.suggestion.guidance",
    ]

    /// The suggested names in Arabic, leaving out names already used.
    static func suggestedNames(excluding existing: [DuaCollection]) -> [String] {
        let usedNames = Set(existing.map(\.name))
        return suggestedNameKeys
            .map { String(localized: $0) }
            .filter { !usedNames.contains($0) }
    }
}
