//
//  RecognizedLine.swift
//  FARD
//

import Foundation

/// One line of text that Vision found in an image.
///
/// `nonisolated` lets this simple value be created off the main thread,
/// where the text recognition runs.
nonisolated struct RecognizedLine: Equatable, Sendable {
    let text: String

    /// true when Vision was not sure about this line.
    /// The review screen underlines these lines so the user checks them.
    let isUncertain: Bool
}
