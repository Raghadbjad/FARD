//
//  GreetingView.swift
//  FARD
//

import SwiftUI

/// "Good evening", the line under it, and today's Hijri date.
struct GreetingView: View {
    let date: Date

    /// The Hijri date in Arabic, e.g. "الثلاثاء، ٢٤ جمادى الآخرة ١٤٤٨ هـ".
    /// Umm al-Qura is the Hijri calendar used in the Gulf.
    private var hijriFormat: Date.FormatStyle {
        Date.FormatStyle(
            date: .complete, time: .omitted,
            locale: AppLocale.arabic,
            calendar: Calendar(identifier: .islamicUmmAlQura)
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(date, format: hijriFormat)
                .font(.footnote)
                .foregroundStyle(AppColors.accent)
            Text(TodayViewModel.isMorning(date) ? "today.greeting.morning" : "today.greeting.evening")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
            Text("today.subtitle")
                .font(.subheadline)
                .foregroundStyle(AppColors.mutedText)
        }
        .padding(.bottom, 8)
    }
}
