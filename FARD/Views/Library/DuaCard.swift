//
//  DuaCard.swift
//  FARD
//

import SwiftUI

/// One dua (or sunnah) in a list: the text in Amiri. Duas also get a heart
/// to add them to the favorites (filled when it is one); sunnahs do not.
struct DuaCard: View {
    let dua: Dua

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            Text(dua.text)
                .font(AppFonts.dua(size: 20))
                .foregroundStyle(AppColors.primaryText)
                .lineSpacing(6)
                // Long duas show the first lines only; the full text is in the editor.
                .lineLimit(4)
                .frame(maxWidth: .infinity, alignment: .leading)

            if dua.kind == .dua {
                FavoriteButton(entry: dua)
                    // Pulls the heart into the corner without shrinking its tap area.
                    .padding(.top, -8)
                    .padding(.trailing, -10)
            }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }
}
