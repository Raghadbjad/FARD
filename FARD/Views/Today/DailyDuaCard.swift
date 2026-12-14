//
//  DailyDuaCard.swift
//  FARD
//

import SwiftUI

/// The big card on the Today screen with today's dua in Amiri.
/// Tapping it opens the dua. (A full Read screen comes later.)
struct DailyDuaCard: View {
    let dua: Dua
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            Text(dua.text)
                .font(AppFonts.dua(size: 26))
                .foregroundStyle(AppColors.primaryText)
                .lineSpacing(10)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
                // The highlighted border from the design marks the main card.
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.accentBorder))
        }
        .buttonStyle(.plain)
    }
}
