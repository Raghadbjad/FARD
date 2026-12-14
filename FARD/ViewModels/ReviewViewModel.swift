//
//  ReviewViewModel.swift
//  FARD
//

import UIKit
import SwiftData
import Observation

/// The logic behind the review screen: read the text from the image,
/// let the user fix it, then save it to the library.
@Observable
final class ReviewViewModel {
    /// What the screen is showing right now.
    enum Phase {
        case reading
        case ready
        case noTextFound
        case failed
    }

    let image: UIImage
    var phase: Phase = .reading
    var lines: [RecognizedLine] = []

    /// The text the user will save. Starts as the recognized text.
    var text = ""

    /// false: show the text with uncertain parts underlined.
    /// true: show the editable text box (after the user taps the text).
    var isEditing = false

    init(image: UIImage) {
        self.image = image
    }

    /// Runs (or re-runs) the text recognition. Any edits are replaced.
    func recognize() async {
        phase = .reading
        isEditing = false
        do {
            lines = try await TextRecognitionService.recognizeLines(in: image)
            text = Self.joinedText(of: lines)
            phase = lines.isEmpty ? .noTextFound : .ready
        } catch {
            phase = .failed
        }
    }

    /// Lines of the same dua usually wrap in a screenshot, so we join
    /// them with a space into one paragraph. The user can fix it in review.
    static func joinedText(of lines: [RecognizedLine]) -> String {
        lines.map(\.text).joined(separator: " ")
    }

    var hasUncertainLines: Bool {
        lines.contains { $0.isUncertain }
    }

    /// The recognized text with the uncertain lines underlined.
    var underlinedText: AttributedString {
        var result = AttributedString()
        for (index, line) in lines.enumerated() {
            if index > 0 { result += AttributedString(" ") }
            var part = AttributedString(line.text)
            if line.isUncertain {
                part.underlineStyle = .single
            }
            result += part
        }
        return result
    }

    var textToSave: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool { phase == .ready && !textToSave.isEmpty }

    func save(in context: ModelContext) {
        guard canSave else { return }
        context.insert(Dua(text: textToSave))
        try? context.save()
    }
}
