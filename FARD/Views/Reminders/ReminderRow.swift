//
//  ReminderRow.swift
//  FARD
//

import SwiftUI

/// One reminder: big time, an on/off switch, the dua (or sunnah) text and the days,
/// and the answering times picked for the dua.
/// Tapping the row opens the dua to change its reminder.
struct ReminderRow: View {
    let dua: Dua
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let reminder = dua.reminder {
                HStack {
                    Text(reminder.timeText)
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(reminder.isOn ? AppColors.primaryText : AppColors.mutedText)
                    Spacer()
                    Toggle("reminders.toggleLabel", isOn: isOnBinding(reminder))
                        .labelsHidden()
                        .tint(AppColors.accent)
                }
            }

            Text(dua.text)
                .font(AppFonts.dua(size: 19))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                if let reminder = dua.reminder {
                    Text(reminder.daysText())
                        .foregroundStyle(AppColors.accent)
                }
                // Tells sunnah reminders apart from dua reminders.
                if dua.kind == .sunnah {
                    Text("reminders.sunnahBadge")
                        .foregroundStyle(AppColors.mutedText)
                }
            }
            .font(.footnote)

            if !dua.answeringTimes.isEmpty { answeringTimesLine }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }

    /// The answering times picked for this dua, e.g. "الثلث الأخير من الليل • بين الأذان والإقامة".
    private var answeringTimesLine: some View {
        let names = AnsweringTime.allCases
            .filter { dua.answeringTimes.contains($0) }
            .map { String(localized: $0.titleKey) }
        return Text(names.joined(separator: " • "))
            .font(.footnote)
            .foregroundStyle(AppColors.accent)
    }

    /// Turning the switch saves the change and updates the notifications.
    private func isOnBinding(_ reminder: DuaReminder) -> Binding<Bool> {
        Binding(
            get: { reminder.isOn },
            set: { isOn in
                dua.reminder?.isOn = isOn
                Task {
                    if isOn { _ = await NotificationService.requestPermissionIfNeeded() }
                    await NotificationService.updateReminder(for: dua)
                }
            }
        )
    }
}
