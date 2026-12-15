//
//  DeleteEntryDialog.swift
//  FARD
//

import SwiftUI
import SwiftData

/// Asks "Delete this dua?" (or sunnah) before deleting it.
/// Shared by the Library and Sunnahs screens.
struct DeleteEntryDialog: ViewModifier {
    @Environment(\.modelContext) private var modelContext

    /// The dua or sunnah waiting to be deleted. The dialog shows while it is set.
    @Binding var entry: Dua?

    func body(content: Content) -> some View {
        content.confirmationDialog(
            entry?.kind.deleteTitle ?? "delete.confirmTitle",
            isPresented: isShown,
            titleVisibility: .visible,
            presenting: entry
        ) { entry in
            Button("action.delete", role: .destructive) { delete(entry) }
        } message: { _ in
            Text("delete.confirmMessage")
        }
    }

    /// Closing the dialog (cancel or tap outside) clears the entry.
    private var isShown: Binding<Bool> {
        Binding(
            get: { entry != nil },
            set: { isShown in
                if !isShown { entry = nil }
            }
        )
    }

    private func delete(_ entry: Dua) {
        // Stop its reminder first, or the notification would keep coming.
        if let key = entry.reminderKey {
            NotificationService.cancelReminder(key: key)
        }
        modelContext.delete(entry)
        try? modelContext.save()
        self.entry = nil
    }
}

extension View {
    /// Shows the delete question while `entry` is set.
    func deleteEntryDialog(for entry: Binding<Dua?>) -> some View {
        modifier(DeleteEntryDialog(entry: entry))
    }
}
