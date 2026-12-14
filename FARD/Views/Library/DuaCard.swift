//
//  DuaCard.swift
//  FARD
//

import SwiftUI

/// One dua in the library list: the text in Amiri, and a small
/// "favorite" label under it when the dua is a favorite.
struct DuaCard: View {
    let dua: Dua

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dua.text)
                .font(AppFonts.dua(size: 20))
                .foregroundStyle(AppColors.primaryText)
                .lineSpacing(6)
                // Long duas show the first lines only; the full text is in the editor.
                .lineLimit(4)
                .frame(maxWidth: .infinity, alignment: .leading)

            if dua.isFavorite {
                Text("dua.favoriteBadge")
                    .font(.footnote)
                    .foregroundStyle(AppColors.accent)
            }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
        // VoiceOver reads the text and the favorite label as one item.
        .accessibilityElement(children: .combine)
    }
}
