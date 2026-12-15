//
//  PeopleViewModel.swift
//  FARD
//

import Foundation

/// Sorting for the "people I pray for" list. Plain functions, easy to test.
enum PeopleViewModel {
    /// People still being prayed for. Whoever waited longest comes first:
    /// never prayed for, then the oldest "last prayed" date.
    static func praying(_ people: [Person]) -> [Person] {
        people.filter { !$0.isAnswered }.sorted { first, second in
            switch (first.lastPrayedAt, second.lastPrayedAt) {
            case (nil, nil): first.createdAt < second.createdAt
            case (nil, _): true
            case (_, nil): false
            case let (firstDate?, secondDate?): firstDate < secondDate
            }
        }
    }

    /// People whose dua was answered, the newest first.
    static func answered(_ people: [Person]) -> [Person] {
        people
            .filter(\.isAnswered)
            .sorted { ($0.answeredAt ?? .distantPast) > ($1.answeredAt ?? .distantPast) }
    }
}
