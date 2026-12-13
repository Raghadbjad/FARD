//
//  DuaEditorView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The "new dua" screen from the design, also used to edit a saved dua.
/// (The reminder part of the design comes back in v0.4.)
struct DuaEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DuaEditorViewModel

    /// Called when the screen should close (after cancel or save).
    let onClose: () -> Void

    init(viewModel: DuaEditorViewModel, onClose: @escaping () -> Void) {
        // A @State property is set up with this underscore form inside init.
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            if viewModel.source == .pasted && !viewModel.isEditing {
                // Apple's paste button reads the clipboard only when tapped,
                // so iOS does not show the "Allow Paste" alert every time.
                PasteButton(payloadType: String.self) { strings in
                    if let first = strings.first {
                        viewModel.usePastedText(first)
                    }
                }
                .tint(AppColors.accent)
            }

            textEditor
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .background(AppColors.background.ignoresSafeArea())
    }

    /// Cancel on one side, title in the middle, save on the other side.
    private var header: some View {
        HStack {
            Button("common.cancel", action: onClose)
                .foregroundStyle(AppColors.mutedText)

            Spacer()

            Text(viewModel.isEditing ? "editor.editTitle" : "editor.newTitle")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Button("common.save") {
                viewModel.save(in: modelContext)
                onClose()
            }
            .fontWeight(.semibold)
            .foregroundStyle(viewModel.canSave ? AppColors.accent : AppColors.mutedText)
            .disabled(!viewModel.canSave)
        }
    }

    private var textEditor: some View {
        ZStack(alignment: .topLeading) {
            if viewModel.text.isEmpty {
                // TextEditor has no placeholder of its own, so we draw one.
                Text("editor.placeholder")
                    .font(AppFonts.dua(size: 24))
                    .foregroundStyle(AppColors.mutedText)
                    .padding(.top, 8)
                    .padding(.horizontal, 5)
                    .accessibilityHidden(true)
            }

            TextEditor(text: $viewModel.text)
                .font(AppFonts.dua(size: 24))
                .foregroundStyle(AppColors.primaryText)
                // Hides the default white background so our card color shows.
                .scrollContentBackground(.hidden)
                .accessibilityLabel(Text("editor.textLabel"))
        }
        .frame(minHeight: 170)
        .padding(14)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }
}

#Preview {
    DuaEditorView(viewModel: DuaEditorViewModel(source: .pasted), onClose: {})
        .modelContainer(for: Dua.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
