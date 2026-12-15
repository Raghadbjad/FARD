//
//  AnsweringTimesSection.swift
//  FARD
//

import SwiftUI
import UIKit

/// "Answering times": a switch for each time a dua is hoped to be answered.
/// When one fires, the notification shows one of the user's own duas.
struct AnsweringTimesSection: View {
    @Bindable var viewModel: AnsweringTimesViewModel
    /// The user's duas, to put one in each notification.
    let duaTexts: [String]

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("answering.title")
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Text("answering.subtitle")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }

            ForEach(AnsweringTime.allCases) { time in
                Toggle(isOn: binding(for: time)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(localized: time.titleKey))
                            .foregroundStyle(AppColors.primaryText)
                        detail(for: time)
                            .font(.footnote)
                            .foregroundStyle(AppColors.accent)
                    }
                }
                .tint(AppColors.accent)
            }

            if viewModel.isLocationDenied { locationNote }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.accentBorder))
    }

    /// The small line under each switch: when it comes next.
    @ViewBuilder
    private func detail(for time: AnsweringTime) -> some View {
        if time == .adhan {
            Text("answering.adhan.detail")
        } else if viewModel.isOn(time), let date = viewModel.nextDate(of: time) {
            Text("answering.next \(date, format: .dateTime.weekday(.wide).hour().minute())")
        }
    }

    private func binding(for time: AnsweringTime) -> Binding<Bool> {
        Binding(
            get: { viewModel.isOn(time) },
            set: { isOn in
                Task { await viewModel.set(time, isOn: isOn, duaTexts: duaTexts) }
            }
        )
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
