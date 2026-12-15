//
//  FavoriteButton.swift
//  FARD
//

import SwiftUI

/// A heart that adds or removes a dua (or sunnah) from the favorites.
/// Filled when it is a favorite.
struct FavoriteButton: View {
    let entry: Dua

    var body: some View {
        Button {
            // SwiftData notices this change and saves it automatically.
            entry.isFavorite.toggle()
        } label: {
            Image(systemName: entry.isFavorite ? "heart.fill" : "heart")
                .font(.body)
                .foregroundStyle(entry.isFavorite ? AppColors.accent : AppColors.mutedText)
                // 44 points is the smallest size that is easy to tap.
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VoiceOver says what tapping will do.
        .accessibilityLabel(Text(entry.isFavorite ? "action.unfavorite" : "action.favorite"))
    }
}
