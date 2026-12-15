//
//  LibraryView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// "My library": every saved dua, with search, favorites, edit and delete.
struct LibraryView: View {
    /// Everything saved, newest first. SwiftData keeps this list up to date.
    @Query(sort: \Dua.createdAt, order: .reverse) private var entries: [Dua]
    @Query(sort: \DuaCollection.createdAt) private var collections: [DuaCollection]

    /// Search and filter. Owned by the tab view, so they are kept when
    /// switching tabs and Home can pick a collection.
    @Bindable var viewModel: LibraryViewModel
    @State private var isAddSheetShown = false
    @State private var duaToEdit: Dua?
    @State private var duaToRead: Dua?
    @State private var duaToDelete: Dua?
    @State private var collectionToRename: DuaCollection?
    @State private var collectionToDelete: DuaCollection?

    /// The library shows duas only; sunnahs have their own tab.
    private var duas: [Dua] {
        entries.filter { $0.kind == .dua }
    }

    var body: some View {
        let visibleDuas = viewModel.visibleDuas(from: duas)

        VStack(alignment: .leading, spacing: 16) {
            header
            searchField
            LibraryFilterBar(
                selection: $viewModel.filter,
                collections: collections,
                onRename: { collectionToRename = $0 },
                onDelete: { collectionToDelete = $0 }
            )

            if visibleDuas.isEmpty {
                EmptyLibraryView(isLibraryEmpty: duas.isEmpty)
                Spacer()
            } else {
                LibraryList(
                    duas: visibleDuas,
                    onOpen: { duaToRead = $0 },
                    onEdit: { duaToEdit = $0 },
                    onDelete: { duaToDelete = $0 }
                )
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel()) { isAddSheetShown = false }
        }
        .sheet(item: $duaToEdit) { dua in
            DuaEditorView(viewModel: DuaEditorViewModel(editing: dua)) {
                duaToEdit = nil
            }
        }
        .fullScreenCover(item: $duaToRead) { dua in
            ReadView(entry: dua) { duaToRead = nil }
        }
        .modifier(CollectionActions(
            collectionToRename: $collectionToRename,
            collectionToDelete: $collectionToDelete,
            onDeleted: { viewModel.filter = .all }
        ))
        .deleteEntryDialog(for: $duaToDelete)
    }

    private var header: some View {
        HStack {
            Text("library.title")
                .font(.title.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            AddDuaButton { isAddSheetShown = true }
        }
    }

    private var searchField: some View {
        TextField("library.searchPlaceholder", text: $viewModel.searchText)
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, 16)
            .frame(minHeight: 46)
            .background(AppColors.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.border))
    }
}

#Preview {
    LibraryView(viewModel: LibraryViewModel())
        .modelContainer(for: Dua.self, inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
