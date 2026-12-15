//
//  Person.swift
//  FARD
//

import Foundation
import SwiftData

/// Someone the user prays for, e.g. "my mother" with the intention "healing".
/// Every field has a default so older saved data opens without a problem.
@Model
final class Person {
    var name: String = ""
    /// A short reason, e.g. "healing" or "success in the exam". Can be empty.
    var intention: String = ""
    var createdAt: Date = Date.now
    /// The last time the user tapped "I prayed for them". Nil means never.
    var lastPrayedAt: Date?
    var prayedCount: Int = 0
    /// Set when the user marks the dua as answered; nil while still praying.
    var answeredAt: Date?
    /// Answering times that remind the user of this person (raw values).
    var answeringTimeValues: [String] = []

    init(name: String, intention: String = "", createdAt: Date = .now) {
        self.name = name
        self.intention = intention
        self.createdAt = createdAt
    }

    var isAnswered: Bool { answeredAt != nil }

    /// The answering times as a set, saved in a fixed order.
    var answeringTimes: Set<AnsweringTime> {
        get { Set(answeringTimeValues.compactMap(AnsweringTime.init(rawValue:))) }
        set { answeringTimeValues = AnsweringTime.allCases.filter { newValue.contains($0) }.map(\.rawValue) }
    }

    /// Called when the user taps "I prayed for them".
    func markPrayed(at date: Date = .now) {
        lastPrayedAt = date
        prayedCount += 1
    }
}
