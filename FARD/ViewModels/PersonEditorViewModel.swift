//
//  PersonEditorViewModel.swift
//  FARD
//

import Foundation
import Observation
import SwiftData

/// Holds what the user types when adding or editing a person.
@Observable
final class PersonEditorViewModel {
    var name = ""
    var intention = ""
    var answeringTimes: Set<AnsweringTime> = []

    /// The person being edited, or nil when adding a new one.
    private let person: Person?

    var isEditing: Bool { person != nil }

    init() {
        person = nil
    }

    init(editing person: Person) {
        self.person = person
        name = person.name
        intention = person.intention
        answeringTimes = person.answeringTimes
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// A name is the only thing needed.
    var canSave: Bool { !trimmedName.isEmpty }

    /// Saves the person and returns it, or nil if there is no name.
    @discardableResult
    func save(in context: ModelContext) -> Person? {
        guard canSave else { return nil }
        let target = person ?? Person(name: trimmedName)
        target.name = trimmedName
        target.intention = intention.trimmingCharacters(in: .whitespacesAndNewlines)
        target.answeringTimes = answeringTimes
        if person == nil { context.insert(target) }
        try? context.save()
        return target
    }
}
