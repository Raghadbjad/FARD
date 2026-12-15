//
//  PeopleView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The full "people I pray for" list: those still prayed for, then the
/// answered ones. Tap a person to edit; press and hold for more.
struct PeopleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Person.createdAt) private var people: [Person]
    let onClose: () -> Void

    @State private var isAddShown = false
    @State private var personToEdit: Person?
    @State private var personToDelete: Person?

    var body: some View {
        let answered = PeopleViewModel.answered(people)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("people.subtitle")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.mutedText)

                    if people.isEmpty { emptyText }

                    ForEach(PeopleViewModel.praying(people)) { row(for: $0) }

                    if !answered.isEmpty {
                        Text("people.answered")
                            .font(.headline)
                            .foregroundStyle(AppColors.primaryText)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 12)
                        ForEach(answered) { row(for: $0) }
                    }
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
                if person.isAnswered {
                    Button("people.restore", systemImage: "arrow.uturn.backward") { setAnswered(person, false) }
                } else {
                    Button("people.markAnswered", systemImage: "heart") { setAnswered(person, true) }
                }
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

    /// Answered people stop getting reminders, so the schedule is rebuilt.
    private func setAnswered(_ person: Person, _ isAnswered: Bool) {
        withAnimation { person.answeredAt = isAnswered ? .now : nil }
        save()
    }

    private func delete(_ person: Person) {
        modelContext.delete(person)
        personToDelete = nil
        save()
    }

    private func save() {
        try? modelContext.save()
        Task { await AnsweringTimeScheduler.rescheduleAll(in: modelContext) }
    }
}
