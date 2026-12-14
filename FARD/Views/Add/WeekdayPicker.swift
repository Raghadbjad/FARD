//
//  WeekdayPicker.swift
//  FARD
//

import SwiftUI

/// Seven round day buttons (ح ن ث ر خ ج س). Tap a day to turn it on or off.
struct WeekdayPicker: View {
    @Binding var selection: Set<Int>

    private let calendar = DuaReminder.arabicCalendar

    var body: some View {
        HStack(spacing: 6) {
            // Apple numbers the days 1 (Sunday) to 7 (Saturday).
            ForEach(1...7, id: \.self) { weekday in
                dayButton(weekday)
            }
        }
    }

    private func dayButton(_ weekday: Int) -> some View {
        let isOn = selection.contains(weekday)

        return Button {
            if isOn {
                selection.remove(weekday)
            } else {
                selection.insert(weekday)
            }
        } label: {
            Text(calendar.veryShortWeekdaySymbols[weekday - 1])
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isOn ? AppColors.background : AppColors.mutedText)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? AppColors.accent : AppColors.border, in: Circle())
        }
        .buttonStyle(.plain)
        // VoiceOver reads the full day name, not one letter.
        .accessibilityLabel(Text(calendar.weekdaySymbols[weekday - 1]))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
