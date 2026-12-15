//
//  ReminderSection.swift
//  FARD
//

import SwiftUI
import UIKit

/// "Remind me of this dua" (or sunnah), all in one card:
/// first the answering times (duas only), then "Custom time" as the last
/// choice, which opens the time wheel and the days.
/// Asks for notification permission the first time a reminder is turned on.
struct ReminderSection: View {
    @Bindable var viewModel: DuaEditorViewModel
    @State private var isPermissionDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(viewModel.kind.reminderToggle)
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            // Answering times are for duas only.
            if viewModel.kind == .dua {
                AnsweringTimesPicker(selection: $viewModel.answeringTimes)
                Divider().overlay(AppColors.border)
            }

            Toggle("reminder.custom", isOn: $viewModel.isReminderOn)
                .font(.subheadline)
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
