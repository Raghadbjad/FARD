//
//  LibraryList.swift
//  FARD
//

import SwiftUI

/// The scrolling list of dua cards, with swipe actions and a long-press menu.
///
/// We use `List` (not ScrollView) because only List supports swipe actions.
/// The modifiers below remove List's default look so our cards show as designed.
struct LibraryList: View {
    let duas: [Dua]
    let onEdit: (Dua) -> Void
    let onDelete: (Dua) -> Void

    var body: some View {
        List(duas) { dua in
            DuaCard(dua: dua)
                // Tapping a card opens it for editing. (v0.3: the Read screen.)
                .onTapGesture { onEdit(dua) }
                .contextMenu { menuButtons(for: dua) }
                .swipeActions(edge: .trailing) {
                    Button("action.delete") { onDelete(dua) }
                        .tint(.red)
                }
                .swipeActions(edge: .leading) {
                    favoriteButton(for: dua)
                        .tint(AppColors.accentBorder)
                }
                // The same actions for VoiceOver users (swipe up/down to pick one).
                .accessibilityActions { menuButtons(for: dua) }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder
    private func menuButtons(for dua: Dua) -> some View {
        favoriteButton(for: dua)
        Button("action.edit") { onEdit(dua) }
        Button("action.delete", role: .destructive) { onDelete(dua) }
    }

    private func favoriteButton(for dua: Dua) -> some View {
        Button(dua.isFavorite ? "action.unfavorite" : "action.favorite") {
            // SwiftData notices this change and saves it automatically.
            dua.isFavorite.toggle()
        }
    }
}
