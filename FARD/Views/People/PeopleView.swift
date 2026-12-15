//
//  PeopleView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The full "in my duas" list. Tap a person to edit; press and hold to delete.
struct PeopleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Person.createdAt) private var people: [Person]
    let onClose: () -> Void

    @State private var isAddShown = false
    @State private var personToEdit: Person?
    @State private var personToDelete: Person?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("people.subtitle")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.mutedText)

                    if people.isEmpty { emptyText }

                    ForEach(PeopleViewModel.sorted(people)) { row(for: $0) }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("people.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.close", action: onClose)
                        .foregroundStyle(AppColors.mutedText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { isAddShown = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel(Text("people.add"))
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
        .sheet(isPresented: $isAddShown) {
            PersonEditorView(viewModel: PersonEditorViewModel()) { isAddShown = false }
        }
        .sheet(item: $personToEdit) { person in
            PersonEditorView(viewModel: PersonEditorViewModel(editing: person)) { personToEdit = nil }
        }
        .confirmationDialog("people.deleteTitle", isPresented: isDeleteShown,
                            titleVisibility: .visible, presenting: personToDelete) { person in
            Button("action.delete", role: .destructive) { delete(person) }
        } message: { _ in
            Text("delete.confirmMessage")
        }
    }

    private func row(for person: Person) -> some View {
        PersonRow(person: person)
            .onTapGesture { personToEdit = person }
            .contextMenu {
                Button("action.edit", systemImage: "pencil") { personToEdit = person }
                Button("action.delete", systemImage: "trash", role: .destructive) { personToDelete = person }
            }
    }

    private var emptyText: some View {
        Text("people.empty")
            .font(.body)
            .foregroundStyle(AppColors.mutedText)
            .padding(.top, 24)
    }

    private var isDeleteShown: Binding<Bool> {
        Binding(get: { personToDelete != nil }, set: { if !$0 { personToDelete = nil } })
    }

    /// Deleting also removes the person's reminders, so the schedule is rebuilt.
    private func delete(_ person: Person) {
        modelContext.delete(person)
        personToDelete = nil
        try? modelContext.save()
        Task { await AnsweringTimeScheduler.rescheduleAll(in: modelContext) }
    }
}
