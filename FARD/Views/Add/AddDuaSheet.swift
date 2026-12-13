//
//  AddDuaSheet.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The "add a dua" sheet from Figma. The user picks how to add the dua,
/// then the same sheet switches to the editor.
/// (Image and link options come in v0.7 and v0.8.)
struct AddDuaSheet: View {
    @Environment(\.dismiss) private var dismiss

    /// nil while the user is still choosing; set once they pick an option.
    @State private var chosenSource: DuaSource?

    var body: some View {
        if let chosenSource {
            DuaEditorView(viewModel: DuaEditorViewModel(source: chosenSource)) {
                dismiss()
            }
        } else {
            options
        }
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("add.title")
                .font(.title2.bold())
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            Text("add.subtitle")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
                .padding(.bottom, 16)

            HStack(spacing: 12) {
                optionButton("add.typed", source: .typed)
                optionButton("add.pasted", source: .pasted)
            }

            Button("common.cancel") { dismiss() }
                .foregroundStyle(AppColors.mutedText)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
        }
        .padding(24)
        .background(AppColors.background.ignoresSafeArea())
    }

    private func optionButton(_ title: LocalizedStringKey, source: DuaSource) -> some View {
        Button {
            chosenSource = source
        } label: {
            Text(title)
                .font(.body)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity, minHeight: 66)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AddDuaSheet()
        .modelContainer(for: Dua.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
