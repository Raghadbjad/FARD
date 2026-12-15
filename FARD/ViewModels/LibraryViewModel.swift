//
//  LibraryViewModel.swift
//  FARD
//

import Foundation
import SwiftData
import Observation

/// The filter pills at the top of the library: all, favorites,
/// or one of the user's collections.
enum LibraryFilter: Hashable {
    case all
    case favorites
    /// A collection, remembered by its database id.
    case collection(PersistentIdentifier)
}

/// The logic behind the library screen: search text and filter.
/// The list of duas itself comes from SwiftData (`@Query`) inside the view.
@Observable
final class LibraryViewModel {
    var searchText = ""
    var filter: LibraryFilter = .all

    /// Returns only the duas that match the current filter and search text.
    /// Favorites come first; otherwise the order stays as given (newest first).
    func visibleDuas(from duas: [Dua]) -> [Dua] {
        let matching = duas.filter { dua in
            passesFilter(dua) && Self.text(dua.text, matches: searchText)
        }
        return matching.filter(\.isFavorite) + matching.filter { !$0.isFavorite }
    }

    private func passesFilter(_ dua: Dua) -> Bool {
        switch filter {
        case .all:
            return true
        case .favorites:
            return dua.isFavorite
        case .collection(let id):
            return dua.collections.contains { $0.persistentModelID == id }
        }
    }

    /// True when `query` is empty or appears inside `text`.
    ///
    /// The search ignores harakat (tashkeel), so "اللهم" finds "اللَّهُمَّ".
    /// It also treats أ / إ / آ like ا, so "اسالك" finds "أسألك".
    /// The saved dua is never changed: we only compare search copies.
    static func text(_ text: String, matches query: String) -> Bool {
        let trimmedQuery = query.trimmingCharacters(in: .whitespaces)
        if trimmedQuery.isEmpty { return true }

        return plainAlef(text).range(
            of: plainAlef(trimmedQuery),
            options: [.diacriticInsensitive, .caseInsensitive]
        ) != nil
    }

    /// Replaces the hamza forms of alef with a plain alef.
    /// `.diacriticInsensitive` handles harakat, but it does not
    /// treat these letters as the same, so we do it by hand.
    private static func plainAlef(_ text: String) -> String {
        var result = text
        for hamzaAlef in ["أ", "إ", "آ"] {
            result = result.replacingOccurrences(of: hamzaAlef, with: "ا")
        }
        return result
    }
}
