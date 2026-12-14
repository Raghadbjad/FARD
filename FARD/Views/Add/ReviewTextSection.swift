//
//  ReviewTextSection.swift
//  FARD
//

import SwiftUI

/// The middle of the review screen. It changes with the reading phase:
/// a spinner, a message, the underlined text, or the editable text box.
struct ReviewTextSection: View {
    @Bindable var viewModel: ReviewViewModel
    var isTextFocused: FocusState<Bool>.Binding

    var body: some View {
        switch viewModel.phase {
        case .reading:
            HStack(spacing: 10) {
                ProgressView()
                Text("review.reading")
                    .foregroundStyle(AppColors.mutedText)
            }
            .frame(maxWidth: .infinity, minHeight: 120)

        case .noTextFound:
            message("review.noText")

        case .failed:
            message("review.failed")

        case .ready:
            if viewModel.isEditing {
                DuaTextBox(text: $viewModel.text, isFocused: isTextFocused)
            } else {
                underlinedPreview
            }
        }
    }

    /// The recognized text with uncertain parts underlined.
    /// Tapping it switches to the editable text box.
    private var underlinedPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                viewModel.isEditing = true
                isTextFocused.wrappedValue = true
            } label: {
                Text(viewModel.underlinedText)
                    .font(AppFonts.dua(size: 24))
                    .foregroundStyle(AppColors.primaryText)
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("review.editHint"))

            if viewModel.hasUncertainLines {
                Text("review.uncertainHint")
                    .font(.footnote)
                    .foregroundStyle(AppColors.accent)
            }
        }
    }

    private func message(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .foregroundStyle(AppColors.mutedText)
            .frame(maxWidth: .infinity, minHeight: 120)
            .multilineTextAlignment(.center)
    }
}
