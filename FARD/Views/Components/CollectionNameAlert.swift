//
//  CollectionNameAlert.swift
//  FARD
//

import SwiftUI

/// An alert with a text field to type a collection name.
/// Used to create a new collection and to rename one.
struct CollectionNameAlert: ViewModifier {
    let title: LocalizedStringKey
    @Binding var isPresented: Bool
    @Binding var name: String
    let onSave: (String) -> Void

    func body(content: Content) -> some View {
        content.alert(title, isPresented: $isPresented) {
            TextField("collections.namePlaceholder", text: $name)
            Button("common.cancel", role: .cancel) {}
            Button("common.save") {
                let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { onSave(trimmed) }
            }
        }
    }
}

extension View {
    /// Shows the collection name alert. See `CollectionNameAlert`.
    func collectionNameAlert(
        _ title: LocalizedStringKey,
        isPresented: Binding<Bool>,
        name: Binding<String>,
        onSave: @escaping (String) -> Void
    ) -> some View {
        modifier(CollectionNameAlert(title: title, isPresented: isPresented, name: name, onSave: onSave))
    }
}
