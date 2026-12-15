//
//  LibraryList.swift
//  FARD
//

import SwiftUI

/// The scrolling list of dua (or sunnah) cards, with swipe actions and a long-press menu.
///
/// We use `List` (not ScrollView) because only List supports swipe actions.
/// The modifiers below remove List's default look so our cards show as designed.
///
/// `Header` is any view to show above the cards, scrolling with them
/// (the Sunnahs screen puts today's sunnah there). The library has none.
struct LibraryList<Header: View>: View {
    let duas: [Dua]
    /// Tapping a card opens it on the reading screen.
    let onOpen: (Dua) -> Void
    let onEdit: (Dua) -> Void
    let onDelete: (Dua) -> Void
    @ViewBuilder let header: () -> Header

    var body: some View {
        List {
            header()
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())

            ForEach(duas) { dua in
                card(for: dua)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func card(for dua: Dua) -> some View {
        DuaCard(dua: dua)
            .onTapGesture { onOpen(dua) }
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

    @ViewBuilder
    private func menuButtons(for dua: Dua) -> some View {
        favoriteButton(for: dua)
        Button("action.edit") { onEdit(dua) }
        Button("action.delete", role: .destructive) { onDelete(dua) }
    }

    /// Favorites are for duas only; sunnahs have no favorite button.
    @ViewBuilder
    private func favoriteButton(for dua: Dua) -> some View {
        if dua.kind == .dua {
            Button(dua.isFavorite ? "action.unfavorite" : "action.favorite") {
                // SwiftData notices this change and saves it automatically.
                dua.isFavorite.toggle()
            }
        }
    }
}

extension LibraryList where Header == EmptyView {
    /// A list with nothing above the cards (used by the library).
    init(duas: [Dua], onOpen: @escaping (Dua) -> Void,
         onEdit: @escaping (Dua) -> Void, onDelete: @escaping (Dua) -> Void) {
        self.init(duas: duas, onOpen: onOpen, onEdit: onEdit, onDelete: onDelete) { EmptyView() }
    }
}
