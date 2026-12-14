//
//  LibraryViewModel.swift
//  FARD
//

import Foundation
import Observation

/// The two filter buttons at the top of the library.
enum LibraryFilter: CaseIterable, Identifiable {
    case all
    case favorites

    var id: Self { self }
}

/// The logic behind the library screen: search text and filter.
/// The list of duas itself comes from SwiftData (`@Query`) inside the view.
@Observable
final class LibraryViewModel {
    var searchText = ""
    var filter: LibraryFilter = .all

    /// Returns only the duas that match the current filter and search text.
    func visibleDuas(from duas: [Dua]) -> [Dua] {
        duas.filter { dua in
            let passesFilter = filter == .all || dua.isFavorite
            return passesFilter && Self.text(dua.text, matches: searchText)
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
