//
//  LibraryFilterBar.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The pills under the search field: All, Favorites, then each collection.
/// Long-press a collection to rename or delete it.
struct LibraryFilterBar: View {
    @Binding var selection: LibraryFilter
    let collections: [DuaCollection]
    let onRename: (DuaCollection) -> Void
    let onDelete: (DuaCollection) -> Void

    var body: some View {
        // Scrolls sideways when there are more collections than fit.
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterPill(title: Text("library.filter.all"), isSelected: selection == .all) {
                    selection = .all
                }
                FilterPill(title: Text("library.filter.favorites"), isSelected: selection == .favorites) {
                    selection = .favorites
                }
                ForEach(collections) { collection in
                    let filter = LibraryFilter.collection(collection.persistentModelID)
                    FilterPill(title: Text(collection.name), isSelected: selection == filter) {
                        selection = filter
                    }
                    .contextMenu {
                        Button("collections.rename") { onRename(collection) }
                        Button("collections.delete", role: .destructive) { onDelete(collection) }
                    }
                }
            }
        }
    }
}

/// One rounded filter button. Filled when selected.
struct FilterPill: View {
    let title: Text
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            title
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? AppColors.background : AppColors.mutedText)
                .padding(.horizontal, 16)
                .frame(minHeight: 34)
                .background(isSelected ? AppColors.accent : AppColors.card, in: Capsule())
                .overlay(Capsule().stroke(isSelected ? .clear : AppColors.border))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
