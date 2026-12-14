//
//  LibraryFilterBar.swift
//  FARD
//

import SwiftUI

/// The "All / Favorites" pill buttons under the search field.
struct LibraryFilterBar: View {
    @Binding var selection: LibraryFilter

    var body: some View {
        HStack(spacing: 8) {
            ForEach(LibraryFilter.allCases) { filter in
                pill(for: filter)
            }
            Spacer()
        }
    }

    private func pill(for filter: LibraryFilter) -> some View {
        let isSelected = filter == selection

        return Button {
            selection = filter
        } label: {
            Text(title(for: filter))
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

    private func title(for filter: LibraryFilter) -> LocalizedStringKey {
        switch filter {
        case .all: "library.filter.all"
        case .favorites: "library.filter.favorites"
        }
    }
}
