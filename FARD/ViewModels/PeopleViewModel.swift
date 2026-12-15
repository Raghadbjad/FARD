//
//  PeopleViewModel.swift
//  FARD
//

import Foundation

/// Sorting for the "in my duas" list. A plain function, easy to test.
enum PeopleViewModel {
    /// Whoever waited longest comes first: never prayed for,
    /// then the oldest "last prayed" date.
    static func sorted(_ people: [Person]) -> [Person] {
        people.sorted { first, second in
            switch (first.lastPrayedAt, second.lastPrayedAt) {
            case (nil, nil): first.createdAt < second.createdAt
            case (nil, _): true
            case (_, nil): false
            case let (firstDate?, secondDate?): firstDate < secondDate
            }
        }
    }
}
