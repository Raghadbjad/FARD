//
//  DuaEditorViewModel.swift
//  FARD
//

import Foundation
import SwiftData
import Observation

/// The logic behind the writing screen (new dua or sunnah, or edit), including its reminder.
///
/// `@Observable` lets SwiftUI redraw the screen whenever a value changes.
@Observable
final class DuaEditorViewModel {
    /// What the user is typing or pasting. The text editor is bound to this.
    var text: String

    // The reminder controls on the screen.
    var isReminderOn: Bool
    var reminderTime: Date
    var reminderWeekdays: Set<Int>

    /// The answering times picked for this dua (last third of the night...).
    var answeringTimes: Set<AnsweringTime>

    /// The collections this dua will be saved in.
    private(set) var selectedCollections: [DuaCollection]

    /// Whether we are writing a dua or a sunnah.
    let kind: EntryKind

    /// The dua being edited, or nil when adding a new one.
    private let existingDua: Dua?

    /// Start the editor for a brand new dua or sunnah
    /// (reminder off until the user turns it on).
    convenience init(kind: EntryKind = .dua) {
        self.init(text: "", kind: kind, reminder: nil, collections: [], answeringTimes: [], existingDua: nil)
    }

    /// Start the editor for a dua or sunnah that is already saved.
    convenience init(editing dua: Dua) {
        self.init(
            text: dua.text, kind: dua.kind, reminder: dua.reminder,
            collections: dua.collections, answeringTimes: dua.answeringTimes, existingDua: dua
        )
    }

    private init(text: String, kind: EntryKind, reminder: DuaReminder?,
                 collections: [DuaCollection], answeringTimes: Set<AnsweringTime>, existingDua: Dua?) {
        let startingReminder = reminder ?? .standard
        self.text = text
        self.kind = kind
        self.answeringTimes = answeringTimes
        self.selectedCollections = collections
        self.existingDua = existingDua
        self.isReminderOn = reminder?.isOn ?? false
        self.reminderTime = startingReminder.timeAsDate()
        self.reminderWeekdays = startingReminder.weekdays
    }

    var isEditing: Bool { existingDua != nil }

    func isSelected(_ collection: DuaCollection) -> Bool {
        selectedCollections.contains { $0.persistentModelID == collection.persistentModelID }
    }

    /// Adds the dua to a collection, or takes it out if it is already in.
    func toggle(_ collection: DuaCollection) {
        if isSelected(collection) {
            selectedCollections.removeAll { $0.persistentModelID == collection.persistentModelID }
        } else {
            selectedCollections.append(collection)
        }
    }

    /// The text we will save: only the empty space at the very start and end
    /// is removed. Nothing inside the dua is touched.
    var textToSave: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Save needs some text, and at least one day if the reminder is on.
    var canSave: Bool {
        !textToSave.isEmpty && (!isReminderOn || !reminderWeekdays.isEmpty)
    }

    /// The reminder built from the screen controls.
    func reminderFromControls(calendar: Calendar = .current) -> DuaReminder {
        let time = calendar.dateComponents([.hour, .minute], from: reminderTime)
        return DuaReminder(
            hour: time.hour ?? 12,
            minute: time.minute ?? 0,
            weekdays: reminderWeekdays,
            isOn: isReminderOn
        )
    }

    /// Saves a new dua, or updates the one being edited.
    /// Returns the saved dua so the screen can schedule its notifications.
    @discardableResult
    func save(in context: ModelContext) -> Dua? {
        guard canSave else { return nil }

        let dua = existingDua ?? Dua(text: textToSave, kind: kind)
        dua.text = textToSave
        if existingDua == nil { context.insert(dua) }
        dua.collections = selectedCollections
        dua.answeringTimes = answeringTimes

        // Keep a turned-off reminder's settings; skip it if it never existed.
        if isReminderOn || dua.reminder != nil {
            dua.reminder = reminderFromControls()
            if dua.reminderKey == nil { dua.reminderKey = UUID() }
        }

        // SwiftData also saves on its own, but saving now means the dua
        // is safe even if the app is closed right away.
        try? context.save()
        return dua
    }
}
