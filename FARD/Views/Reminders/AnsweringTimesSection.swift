//
//  AnsweringTimesSection.swift
//  FARD
//

import SwiftUI

/// "Answering times" on the Reminders screen: which times are in use
/// and when each comes next. The times are picked for each dua in its
/// writing screen, so this card only shows them.
struct AnsweringTimesSection: View {
    /// All saved entries, to see which answering times are used.
    let duas: [Dua]
    @State private var viewModel = AnsweringTimesViewModel()

    private var usedTimes: [AnsweringTime] {
        let used = AnsweringTimeScheduler.duaTextsByTime(duas).keys
        return AnsweringTime.allCases.filter { used.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("answering.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            if usedTimes.isEmpty {
                Text("answering.hint")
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
