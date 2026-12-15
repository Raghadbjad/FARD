//
//  EntryKind.swift
//  FARD
//

import Foundation

/// What a saved text is: a dua, or a sunnah the user wants to revive.
///
/// Both are saved the same way (text + reminder), so they share the `Dua`
/// model and this value tells them apart.
enum EntryKind: String, CaseIterable {
    case dua
    case sunnah
}
