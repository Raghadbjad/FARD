//
//  AnsweringTimesPicker.swift
//  FARD
//

import SwiftUI
import UIKit

/// "Remind me at the answering times": a switch for each time.
/// This dua itself is sent at the times that are on.
struct AnsweringTimesPicker: View {
    @Bindable var viewModel: DuaEditorViewModel
    @State private var location = AnsweringTimesViewModel()
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("answering.pickerTitle")
                .foregroundStyle(AppColors.primaryText)

            ForEach(AnsweringTime.allCases) { time in
                Toggle(isOn: binding(for: time)) {
                    Text(String(localized: time.titleKey))
                        .font(.subheadline)
                        .foregroundStyle(AppColors.primaryText)
                }
                .tint(AppColors.accent)
            }

            if location.isLocationDenied { locationNote }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }

    private func binding(for time: AnsweringTime) -> Binding<Bool> {
        Binding(
            get: { viewModel.answeringTimes.contains(time) },
            set: { isOn in
                if isOn {
                    viewModel.answeringTimes.insert(time)
                    turnedOn(time)
                } else {
                    viewModel.answeringTimes.remove(time)
                }
            }
        )
    }

    /// Prayer times need the place, and the reminder needs notifications.
    /// Without a place the switch goes back off.
    private func turnedOn(_ time: AnsweringTime) {
        Task {
            guard await location.updateLocation() else {
                viewModel.answeringTimes.remove(time)
                return
            }
            _ = await NotificationService.requestPermissionIfNeeded()
        }
    }

    /// Shown when the location is off for the app, with a way to fix it.
    private var locationNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("answering.locationDenied")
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
}
