//
//  LibraryView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// "My library": every saved dua, with search, favorites, edit and delete.
struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext

    /// All saved duas, newest first. SwiftData keeps this list up to date.
    @Query(sort: \Dua.createdAt, order: .reverse) private var duas: [Dua]
    @Query(sort: \DuaCollection.createdAt) private var collections: [DuaCollection]

    @State private var viewModel = LibraryViewModel()
    @State private var isAddSheetShown = false
    @State private var duaToEdit: Dua?
    @State private var duaToDelete: Dua?
    @State private var collectionToRename: DuaCollection?
    @State private var collectionToDelete: DuaCollection?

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
        .modifier(CollectionActions(
            collectionToRename: $collectionToRename,
            collectionToDelete: $collectionToDelete,
            onDeleted: { viewModel.filter = .all }
        ))
        .confirmationDialog(
            "delete.confirmTitle",
            isPresented: isDeleteDialogShown,
            titleVisibility: .visible,
            presenting: duaToDelete
        ) { dua in
            Button("action.delete", role: .destructive) { delete(dua) }
        } message: { _ in
            Text("delete.confirmMessage")
        }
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

    /// The dialog is shown while there is a dua waiting to be deleted.
    private var isDeleteDialogShown: Binding<Bool> {
        Binding(
            get: { duaToDelete != nil },
            set: { isShown in
                if !isShown { duaToDelete = nil }
            }
        )
    }

    private func delete(_ dua: Dua) {
        // Stop its reminder first, or the notification would keep coming.
        if let key = dua.reminderKey {
            NotificationService.cancelReminder(key: key)
        }
        modelContext.delete(dua)
        try? modelContext.save()
        duaToDelete = nil
    }
}

#Preview {
    LibraryView()
        .modelContainer(for: Dua.self, inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
