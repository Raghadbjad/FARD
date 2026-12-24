//
//  Dhikr.swift
//  FARD
//

import Foundation

/// One dhikr, read from `adhkar.json`. The text is shown exactly as written there.
struct Dhikr: Decodable, Equatable {
    /// The name of the surah or verse. Nil for the other adhkar.
    let title: String?
    let text: String
    /// How many times it is repeated.
    let count: Int
    /// The repeat count in words, e.g. "three times". Nil when it is read once.
    let countNote: String?
    /// Who narrated it.
    let source: String
}
