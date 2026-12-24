//
//  ShareTextBox.swift
//  FARDShare
//

import SwiftUI

/// The text box in Amiri. It looks like the app's own writing box.
struct ShareTextBox: View {
    @Binding var text: String
    let isSunnah: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                // TextEditor has no placeholder of its own, so we draw one.
                Text(isSunnah ? "share.placeholder.sunnah" : "share.placeholder.dua")
                    .foregroundStyle(ShareColors.muted)
                    .padding(.top, 8)
                    .padding(.horizontal, 5)
                    .accessibilityHidden(true)
            }

            TextEditor(text: $text)
                .foregroundStyle(ShareColors.primaryText)
                // Hides the default background so our card color shows.
                .scrollContentBackground(.hidden)
                .accessibilityLabel(Text(isSunnah ? "share.text.sunnah" : "share.text.dua"))
        }
        .font(ShareColors.dua(size: 24))
        .frame(minHeight: 170)
        .padding(14)
        .background(ShareColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(ShareColors.border))
    }
}
