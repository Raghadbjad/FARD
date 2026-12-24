//
//  AdhkarReminderSection.swift
//  FARD
//

import SwiftUI
import UIKit

/// "Adhkar reminder" on the Reminders screen: a switch and a time
/// for the morning, and the same for the evening.
struct AdhkarReminderSection: View {
    @State private var isPermissionDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("adhkar.reminder.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            AdhkarReminderRow(time: .morning, isPermissionDenied: $isPermissionDenied)
            Divider().overlay(AppColors.border)
            AdhkarReminderRow(time: .evening, isPermissionDenied: $isPermissionDenied)

            if isPermissionDenied { permissionNote }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }

    /// Shown when notifications are off for the app, with a way to fix it.
    private var permissionNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("reminder.permissionDenied")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
            Button("reminder.openSettings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(AppColors.accent)
        }
    }
}

/// The switch of one set, and its time while it is on.
struct AdhkarReminderRow: View {
    let time: AdhkarTime
    @Binding var isPermissionDenied: Bool

    @State private var isOn: Bool
    @State private var clock: Date

    init(time: AdhkarTime, isPermissionDenied: Binding<Bool>) {
        self.time = time
        _isPermissionDenied = isPermissionDenied
        _isOn = State(initialValue: AdhkarReminderService.isOn(time))
        // The time picker needs a full date, so we use the chosen time of today.
        let saved = AdhkarReminderService.clock(for: time)
        let date = Calendar.current.date(
            bySettingHour: saved.hour ?? 0, minute: saved.minute ?? 0, second: 0, of: .now
        )
        _clock = State(initialValue: date ?? .now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(time.title, isOn: $isOn)
                .font(.subheadline)
                .foregroundStyle(AppColors.primaryText)
                .tint(AppColors.accent)
            if isOn {
                DatePicker("reminder.time", selection: $clock, displayedComponents: .hourAndMinute)
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
        }
        .onChange(of: isOn) { _, newValue in
            Task { await switchChanged(newValue) }
        }
        .onChange(of: clock) { Task { await store() } }
    }

    /// Without permission the reminder could never show, so turn it off again.
    private func switchChanged(_ newValue: Bool) async {
        if newValue {
            guard await NotificationService.requestPermissionIfNeeded() else {
                isPermissionDenied = true
                isOn = false
                return
            }
            isPermissionDenied = false
        }
        await store()
    }

    private func store() async {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: clock)
        AdhkarReminderService.save(isOn: isOn, clock: parts, for: time)
        await AdhkarReminderService.reschedule(time)
    }
}
