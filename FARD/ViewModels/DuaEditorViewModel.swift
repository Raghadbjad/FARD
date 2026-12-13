//
//  DuaEditorViewModel.swift
//  FARD
//

import Foundation
import SwiftData
import Observation

/// The logic behind the "new dua" / "edit dua" screen.
///
/// `@Observable` lets SwiftUI redraw the screen whenever `text` changes.
@Observable
final class DuaEditorViewModel {
    /// What the user is typing. The text editor is bound to this.
    var text: String

    /// The dua being edited, or nil when adding a new one.
    private let existingDua: Dua?

    /// How a new dua is added (typed or pasted).
    let source: DuaSource

    /// Start the editor for a brand new dua.
    init(source: DuaSource) {
        self.text = ""
        self.source = source
        self.existingDua = nil
    }

    /// Start the editor for a dua that is already saved.
    init(editing dua: Dua) {
        self.text = dua.text
        self.source = dua.source
        self.existingDua = dua
    }

    var isEditing: Bool { existingDua != nil }

    /// The text we will save: only the empty space at the very start and end
    /// is removed. Nothing inside the dua is touched.
    var textToSave: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The save button is disabled while the text is empty.
    var canSave: Bool { !textToSave.isEmpty }

    /// Puts the copied text into the editor (used by the paste button).
    func usePastedText(_ pasted: String) {
        text = pasted
    }

    /// Saves a new dua, or updates the text of the one being edited.
    func save(in context: ModelContext) {
        guard canSave else { return }

        if let existingDua {
            existingDua.text = textToSave
        } else {
            context.insert(Dua(text: textToSave, source: source))
        }
        // SwiftData also saves on its own, but saving now means the dua
        // is safe even if the app is closed right away.
        try? context.save()
    }
}
