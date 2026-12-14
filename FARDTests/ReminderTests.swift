//
//  ReminderTests.swift
//  FARDTests
//

import Testing
import Foundation
import SwiftData
@testable import FARD

/// Checks reminder times, days text and saving.
@MainActor
struct ReminderTests {

    @Test func everyDayIsOneDailyTrigger() {
        let reminder = DuaReminder(hour: 12, minute: 0, weekdays: DuaReminder.allWeekdays, isOn: true)
        let triggers = NotificationService.triggerComponents(for: reminder)

        #expect(triggers.count == 1)
        #expect(triggers.first?.hour == 12)
        #expect(triggers.first?.minute == 0)
        // No weekday means "every day at this time".
        #expect(triggers.first?.weekday == nil)
    }

    @Test func chosenDaysGetOneTriggerEach() {
        // 6 = Friday, 1 = Sunday.
        let reminder = DuaReminder(hour: 21, minute: 30, weekdays: [6, 1], isOn: true)
        let triggers = NotificationService.triggerComponents(for: reminder)

        #expect(triggers.map(\.weekday) == [1, 6])
        #expect(triggers.allSatisfy { $0.hour == 21 && $0.minute == 30 })
    }

    @Test func daysTextNamesTheChosenDays() {
        let friday = DuaReminder(hour: 12, minute: 0, weekdays: [6], isOn: true)
        #expect(friday.daysText() == "الجمعة")

        let everyDay = DuaReminder.standard
        #expect(everyDay.daysText() == String(localized: "reminder.everyDay"))
    }

    @Test func cannotSaveReminderWithNoDays() {
        let viewModel = DuaEditorViewModel()
        viewModel.text = "dua"
        viewModel.isReminderOn = true
        viewModel.reminderWeekdays = []
        #expect(!viewModel.canSave)
    }

    @Test func savingWithReminderStoresItAndAKey() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: Dua.self, configurations: configuration))

        let viewModel = DuaEditorViewModel()
        viewModel.text = "dua"
        viewModel.isReminderOn = true
        viewModel.reminderTime = DuaReminder(hour: 0, minute: 0, weekdays: [], isOn: true).timeAsDate()
        let saved = viewModel.save(in: context)

        #expect(saved?.reminder?.hour == 0)
        #expect(saved?.reminder?.isOn == true)
        #expect(saved?.reminderKey != nil)
    }

    @Test func savingWithoutReminderAddsNone() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: Dua.self, configurations: configuration))

        let viewModel = DuaEditorViewModel()
        viewModel.text = "dua"
        let saved = viewModel.save(in: context)

        #expect(saved?.reminder == nil)
        #expect(saved?.reminderKey == nil)
    }
}
