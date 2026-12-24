//
//  AdhkarReminderTests.swift
//  FARDTests
//

import Testing
import Foundation
@testable import FARD

/// Checks the saved choices of the adhkar reminders.
@MainActor
struct AdhkarReminderTests {

    private func makeDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "AdhkarReminderTests-\(UUID().uuidString)"))
    }

    @Test func offUntilTheUserTurnsItOn() throws {
        let defaults = try makeDefaults()
        #expect(!AdhkarReminderService.isOn(.morning, defaults: defaults))
        #expect(AdhkarReminderService.clock(for: .morning, defaults: defaults).hour == 6)
        #expect(AdhkarReminderService.clock(for: .evening, defaults: defaults).hour == 17)
    }

    @Test func eachSetKeepsItsOwnTime() throws {
        let defaults = try makeDefaults()
        AdhkarReminderService.save(
            isOn: true, clock: DateComponents(hour: 0, minute: 5), for: .evening, defaults: defaults
        )
        let evening = AdhkarReminderService.clock(for: .evening, defaults: defaults)

        #expect(AdhkarReminderService.isOn(.evening, defaults: defaults))
        #expect(evening.hour == 0 && evening.minute == 5)
        #expect(!AdhkarReminderService.isOn(.morning, defaults: defaults))
    }

    @Test func tappedNotificationOpensTheRightSet() {
        #expect(AdhkarReminderService.time(fromNotification: "adhkar-morning") == .morning)
        #expect(AdhkarReminderService.time(fromNotification: "adhkar-evening") == .evening)
        #expect(AdhkarReminderService.time(fromNotification: "answering-3") == nil)
    }
}
