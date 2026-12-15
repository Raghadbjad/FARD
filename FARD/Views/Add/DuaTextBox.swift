//
//  DuaTextBox.swift
//  FARD
//

import SwiftUI

/// The big text box for writing a dua (or sunnah) in Amiri, with a placeholder.
/// Used by the writing screen and the review screen.
struct DuaTextBox: View {
    @Binding var text: String

    /// Picks the placeholder and the VoiceOver label (dua or sunnah).
    var kind: EntryKind = .dua

    /// Lets the parent screen put the cursor in the box (or take it out).
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                // TextEditor has no placeholder of its own, so we draw one.
                Text(kind.placeholder)
                    .font(AppFonts.dua(size: 24))
                    .foregroundStyle(AppColors.mutedText)
                    .padding(.top, 8)
                    .padding(.horizontal, 5)
                    .accessibilityHidden(true)
            }

            TextEditor(text: $text)
                .focused(isFocused)
                .font(AppFonts.dua(size: 24))
                .foregroundStyle(AppColors.primaryText)
                // Hides the default white background so our card color shows.
                .scrollContentBackground(.hidden)
                .accessibilityLabel(Text(kind.textLabel))
        }
        .frame(minHeight: 170)
        .padding(14)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }
}
