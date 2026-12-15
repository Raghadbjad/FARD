//
//  AnsweringTimesSection.swift
//  FARD
//

import SwiftUI
import SwiftData

/// "Answering times" on the Reminders screen: which times are in use
/// and when each comes next. The times are picked for each dua in its
/// writing screen, so this card only shows them.
struct AnsweringTimesSection: View {
    /// All saved entries, to see which answering times are used.
    let duas: [Dua]
    /// People picked for answering times use them too.
    @Query private var people: [Person]
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = AnsweringTimesViewModel()
    @State private var isStartAlertOn = AnsweringSettings.isLastThirdAlertOn

    private var usedTimes: [AnsweringTime] {
        let used = AnsweringTimeScheduler.textsByTime(duas: duas, people: people).keys
        return AnsweringTime.allCases.filter { used.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("answering.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            startAlertToggle
            Divider().overlay(AppColors.border)

            if usedTimes.isEmpty {
                Text("answering.hint")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }

            if viewModel.isLocationDenied {
                Text("answering.locationDenied")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }

            ForEach(usedTimes) { time in
                HStack {
                    Text(String(localized: time.titleKey))
                        .font(.subheadline)
                        .foregroundStyle(AppColors.primaryText)
                    Spacer()
                    detail(for: time)
                        .font(.footnote)
                        .foregroundStyle(AppColors.accent)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.accentBorder))
    }

    /// The separate alert when the last third of the night begins.
    private var startAlertToggle: some View {
        Toggle(isOn: $isStartAlertOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text("answering.lastThirdAlert")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.primaryText)
                if isStartAlertOn, let date = viewModel.nextDate(of: .lastThird) {
                    Text(date, format: .dateTime.weekday(.wide).hour().minute())
                        .font(.footnote)
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
        .tint(AppColors.accent)
        .onChange(of: isStartAlertOn) { _, isOn in
            Task { await startAlertChanged(isOn) }
        }
    }

    /// Saves the choice; turning it on needs the place and notifications.
    private func startAlertChanged(_ isOn: Bool) async {
        if isOn {
            guard await viewModel.updateLocation() else {
                isStartAlertOn = false
                return
            }
            _ = await NotificationService.requestPermissionIfNeeded()
        }
        AnsweringSettings.isLastThirdAlertOn = isOn
        await AnsweringTimeScheduler.rescheduleAll(in: modelContext)
    }

    /// When the time comes next (the adhan one comes 5 times a day).
    @ViewBuilder
    private func detail(for time: AnsweringTime) -> some View {
        if time == .adhan {
            Text("answering.adhan.detail")
        } else if let date = viewModel.nextDate(of: time) {
            Text(date, format: .dateTime.weekday(.wide).hour().minute())
        }
    }
}
