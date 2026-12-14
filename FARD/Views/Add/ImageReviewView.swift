//
//  ImageReviewView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The review screen (Figma: Review). Shows the original image and the
/// text read from it. The user fixes the text, then saves it.
struct ImageReviewView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ReviewViewModel
    @FocusState private var isTextFocused: Bool

    /// Called after saving, to close the whole writing sheet.
    let onSaved: () -> Void

    init(image: UIImage, onSaved: @escaping () -> Void) {
        _viewModel = State(initialValue: ReviewViewModel(image: image))
        self.onSaved = onSaved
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
                viewModel.save(in: modelContext)
                onSaved()
            } label: {
                Text("review.save")
                    .font(.headline)
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(AppColors.accent, in: Capsule())
            }
            .disabled(!viewModel.canSave)
            .opacity(viewModel.canSave ? 1 : 0.5)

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
