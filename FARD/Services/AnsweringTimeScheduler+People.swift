//
//  AnsweringTimeScheduler+People.swift
//  FARD
//

import Foundation
import SwiftData

extension AnsweringTimeScheduler {
    /// For each answering time, the notification texts: the picked duas
    /// first, then "Pray for <name>" for each picked person.
    /// People whose dua was answered are not reminded any more.
    static func textsByTime(duas: [Dua], people: [Person]) -> [AnsweringTime: [String]] {
        var result = duaTextsByTime(duas)
        for person in people where !person.isAnswered {
            for time in person.answeringTimes {
                result[time, default: []].append(reminderText(for: person))
            }
        }
        return result
    }

    /// "Pray for my mother", or "Pray for my mother (healing)".
    static func reminderText(for person: Person) -> String {
        if person.intention.isEmpty {
            return String(localized: "people.reminderBody \(person.name)")
        }
        return String(localized: "people.reminderBodyWithIntention \(person.name) \(person.intention)")
    }

    /// Reads every dua and person from the database and schedules again.
    /// Used after any change that can move a reminder.
    static func rescheduleAll(in context: ModelContext) async {
        let duas = (try? context.fetch(FetchDescriptor<Dua>())) ?? []
        let people = (try? context.fetch(FetchDescriptor<Person>())) ?? []
        await reschedule(duas: duas, people: people)
    }
}
