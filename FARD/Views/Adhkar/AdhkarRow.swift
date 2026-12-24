//
//  AdhkarRow.swift
//  FARD
//

import SwiftUI

/// One dhikr in the list: its number (or a check), the surah name
/// or the first line of its text, and how many times it is read.
struct AdhkarRow: View {
    let dhikr: Dhikr
    let number: Int
    let isDone: Bool
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                badge
                VStack(alignment: .leading, spacing: 2) {
                    Text(dhikr.title ?? dhikr.text)
                        .font(AppFonts.dua(size: 19))
                        .foregroundStyle(isDone ? AppColors.mutedText : AppColors.primaryText)
                        .lineLimit(1)
                    times
                        .font(.footnote)
                        .foregroundStyle(AppColors.mutedText)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isDone ? Text("adhkar.allDone") : Text(verbatim: ""))
    }

    private var badge: some View {
        ZStack {
            Circle().stroke(AppColors.accentBorder)
            if isDone {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppColors.accent)
            } else {
                // A number format follows the app locale, so it shows Arabic digits.
                Text(number, format: .number)
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
        }
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
    }

    private var times: Text {
        if let note = dhikr.countNote { return Text(note) }
        return Text("adhkar.once")
    }
}
