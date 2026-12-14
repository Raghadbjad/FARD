//
//  NextReminderCard.swift
//  FARD
//

import SwiftUI

/// "Your next reminder": the dua that will be sent next, and its time.
struct NextReminderCard: View {
    let dua: Dua
    let date: Date

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("today.nextReminder")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppColors.primaryText)

                HStack(spacing: 6) {
                    Text(dua.text)
                        .font(AppFonts.dua(size: 15))
                        .lineLimit(1)
                    Text(verbatim: "·")
                        .accessibilityHidden(true)
                    Text(date, format: timeFormat)
                        .font(.footnote)
                }
                .foregroundStyle(AppColors.mutedText)
            }
            Spacer()
            Circle()
                .fill(AppColors.accent)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
        .accessibilityElement(children: .combine)
    }

    /// Time only when it is today, otherwise the weekday too.
    private var timeFormat: Date.FormatStyle {
        let base = Date.FormatStyle(date: .omitted, time: .shortened)
        let withDay = base.weekday(.wide)
        return Calendar.current.isDateInToday(date) ? base : withDay
    }
}
