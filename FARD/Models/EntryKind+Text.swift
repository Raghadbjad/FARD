//
//  EntryKind+Text.swift
//  FARD
//

import SwiftUI

/// The words that change between a dua and a sunnah.
/// Every key is in Localizable.xcstrings.
extension EntryKind {
    var newTitle: LocalizedStringKey {
        self == .dua ? "editor.newTitle" : "editor.newSunnahTitle"
    }

    var editTitle: LocalizedStringKey {
        self == .dua ? "editor.editTitle" : "editor.editSunnahTitle"
    }

    var placeholder: LocalizedStringKey {
        self == .dua ? "editor.placeholder" : "editor.sunnahPlaceholder"
    }

    var textLabel: LocalizedStringKey {
        self == .dua ? "editor.textLabel" : "editor.sunnahTextLabel"
    }

    var reminderToggle: LocalizedStringKey {
        self == .dua ? "reminder.toggle" : "reminder.sunnahToggle"
    }

    var deleteTitle: LocalizedStringKey {
        self == .dua ? "delete.confirmTitle" : "delete.sunnahConfirmTitle"
    }
}
