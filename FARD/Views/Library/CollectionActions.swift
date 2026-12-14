//
//  CollectionActions.swift
//  FARD
//

import SwiftUI
import SwiftData

/// Rename and delete for a collection in the library.
/// Deleting a collection never deletes its duas; they stay in the library.
struct CollectionActions: ViewModifier {
    @Environment(\.modelContext) private var modelContext

    @Binding var collectionToRename: DuaCollection?
    @Binding var collectionToDelete: DuaCollection?
    /// Called after a delete, so the library can go back to "All".
    let onDeleted: () -> Void

    @State private var newName = ""

    func body(content: Content) -> some View {
        content
            .collectionNameAlert(
                "collections.rename",
                isPresented: isShown($collectionToRename),
                name: $newName
            ) { name in
                collectionToRename?.name = name
                try? modelContext.save()
            }
            .onChange(of: collectionToRename) {
                newName = collectionToRename?.name ?? ""
            }
            .confirmationDialog(
                "collections.deleteTitle",
                isPresented: isShown($collectionToDelete),
                titleVisibility: .visible,
                presenting: collectionToDelete
            ) { collection in
                Button("collections.delete", role: .destructive) {
                    modelContext.delete(collection)
                    try? modelContext.save()
                    onDeleted()
                }
            } message: { _ in
                Text("collections.deleteMessage")
            }
    }

    /// true while there is a collection waiting; setting false clears it.
    private func isShown(_ item: Binding<DuaCollection?>) -> Binding<Bool> {
        Binding(
            get: { item.wrappedValue != nil },
            set: { isShown in
                if !isShown { item.wrappedValue = nil }
            }
        )
    }
}
