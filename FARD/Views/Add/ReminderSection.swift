//
//  ReminderSection.swift
//  FARD
//

import SwiftUI
import UIKit

/// "Remind me of this dua" (or sunnah): a switch, the time wheel and the days.
/// Asks for notification permission the first time the switch is turned on.
struct ReminderSection: View {
    @Bindable var viewModel: DuaEditorViewModel
    @State private var isPermissionDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle(viewModel.kind.reminderToggle, isOn: $viewModel.isReminderOn)
                .tint(AppColors.accent)
                .foregroundStyle(AppColors.primaryText)
                .onChange(of: viewModel.isReminderOn) { _, isOn in
                    if isOn { askPermission() }
                }

            if viewModel.isReminderOn {
                DatePicker("reminder.time", selection: $viewModel.reminderTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)

                WeekdayPicker(selection: $viewModel.reminderWeekdays)

                Text(viewModel.reminderFromControls().daysText())
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
                    .frame(maxWidth: .infinity)
            }

            if isPermissionDenied { permissionNote }
        }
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
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(AppColors.accent)
        }
    }

    private func askPermission() {
        Task {
            let isAllowed = await NotificationService.requestPermissionIfNeeded()
            if !isAllowed {
                // Without permission the reminder could never show, so turn it off.
                viewModel.isReminderOn = false
                isPermissionDenied = true
            } else {
                isPermissionDenied = false
            }
        }
    }
}
