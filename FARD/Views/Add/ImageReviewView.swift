//
//  ImageReviewView.swift
//  FARD
//

import SwiftUI

/// The review screen (Figma: Review). Shows the original image and the
/// text read from it. The user checks the text, then goes back to the
/// writing screen with it, to add a reminder and save there.
struct ImageReviewView: View {
    @State private var viewModel: ReviewViewModel
    @FocusState private var isTextFocused: Bool

    /// Hands the reviewed text back to the writing screen.
    let onUseText: (String) -> Void

    init(image: UIImage, onUseText: @escaping (String) -> Void) {
        _viewModel = State(initialValue: ReviewViewModel(image: image))
        self.onUseText = onUseText
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Image(uiImage: viewModel.image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .accessibilityLabel(Text("review.originalImage"))

                Text("review.extractedLabel")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)

                ReviewTextSection(viewModel: viewModel, isTextFocused: $isTextFocused)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
        }
        .background(AppColors.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { bottomButtons }
        .navigationTitle("review.title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppColors.background, for: .navigationBar)
        // Starts reading the text as soon as the screen appears.
        .task { await viewModel.recognize() }
    }

    private var bottomButtons: some View {
        VStack(spacing: 10) {
            Button {
                onUseText(viewModel.textToUse)
            } label: {
                Text("review.continue")
                    .font(.headline)
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(AppColors.accent, in: Capsule())
            }
            .disabled(!viewModel.canContinue)
            .opacity(viewModel.canContinue ? 1 : 0.5)

            Button {
                Task { await viewModel.recognize() }
            } label: {
                Text("review.retry")
                    .foregroundStyle(AppColors.primaryText)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .overlay(Capsule().stroke(AppColors.border))
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .background(AppColors.background)
    }
}
