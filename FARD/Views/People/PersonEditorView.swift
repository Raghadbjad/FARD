//
//  PersonEditorView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// Add or edit a person: the name, an optional intention, and the
/// answering times that should remind the user of them.
struct PersonEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: PersonEditorViewModel
    @FocusState private var isNameFocused: Bool
    let onClose: () -> Void

    init(viewModel: PersonEditorViewModel, onClose: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    field("people.name", prompt: "people.namePlaceholder", text: $viewModel.name)
                        .focused($isNameFocused)
                    field("people.intention", prompt: "people.intentionPlaceholder", text: $viewModel.intention)
                    reminderCard
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle(viewModel.isEditing ? LocalizedStringKey("people.editTitle") : "people.newTitle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.background, for: .navigationBar)
            .toolbar { toolbarButtons }
            .onAppear { isNameFocused = !viewModel.isEditing }
        }
    }

    /// A label above a text field, inside a card.
    private func field(_ title: LocalizedStringKey, prompt: LocalizedStringKey,
                       text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
            TextField(title, text: text, prompt: Text(prompt).foregroundStyle(AppColors.mutedText))
                .font(.title3)
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("people.reminderTitle")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
            AnsweringTimesPicker(selection: $viewModel.answeringTimes)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }

    @ToolbarContentBuilder
    private var toolbarButtons: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("common.cancel", action: onClose)
                .foregroundStyle(AppColors.mutedText)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("common.save") {
                if viewModel.save(in: modelContext) != nil {
                    Task { await AnsweringTimeScheduler.rescheduleAll(in: modelContext) }
                }
                onClose()
            }
            .fontWeight(.semibold)
            .disabled(!viewModel.canSave)
        }
    }
}
