//
//  DuaEditorView.swift
//  FARD
//

import SwiftUI
import SwiftData
import PhotosUI

/// The writing screen, like composing a tweet: type or paste the dua,
/// or tap the photo button to read the text from an image.
/// Also used to edit a saved dua (then the photo button is hidden),
/// and to write sunnahs (same screen, without collections).
struct DuaEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DuaEditorViewModel

    /// Moves the cursor into the text box as soon as the screen opens.
    @FocusState private var isTextFocused: Bool

    /// The photo the user picked, and the image loaded from it.
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var imageToReview: UIImage?

    /// Called when the screen should close (after cancel or save).
    let onClose: () -> Void

    init(viewModel: DuaEditorViewModel, onClose: @escaping () -> Void) {
        // A @State property is set up with this underscore form inside init.
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    DuaTextBox(text: $viewModel.text, kind: viewModel.kind, isFocused: $isTextFocused)
                    // Collections are for duas only.
                    if viewModel.kind == .dua {
                        CollectionPicker(viewModel: viewModel)
                    }
                    ReminderSection(viewModel: viewModel)
                    // Answering times are for duas only.
                    if viewModel.kind == .dua {
                        AnsweringTimesPicker(viewModel: viewModel)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            // Dragging the list down hides the keyboard, to reach the reminder.
            .scrollDismissesKeyboard(.interactively)
            .background(AppColors.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                if !viewModel.isEditing { photoButtonBar }
            }
            .navigationTitle(viewModel.isEditing ? viewModel.kind.editTitle : viewModel.kind.newTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.background, for: .navigationBar)
            .toolbar { toolbarButtons }
            .onAppear { isTextFocused = true }
            .onChange(of: pickedPhoto) { loadPickedPhoto() }
            // Opens the review screen once the picked image is loaded.
            .navigationDestination(item: $imageToReview) { image in
                ImageReviewView(image: image) { reviewedText in
                    // Back to the writing screen, with the text filled in,
                    // so the user can still add a reminder before saving.
                    viewModel.text = reviewedText
                    imageToReview = nil
                }
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarButtons: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("common.cancel", action: onClose)
                .foregroundStyle(AppColors.mutedText)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("common.save") {
                if let dua = viewModel.save(in: modelContext) {
                    // Schedule (or update) the dua's notifications in the background.
                    let allDuas = (try? modelContext.fetch(FetchDescriptor<Dua>())) ?? []
                    Task {
                        await NotificationService.updateReminder(for: dua)
                        await AnsweringTimeScheduler.reschedule(duas: allDuas)
                    }
                }
                onClose()
            }
            .fontWeight(.semibold)
            .disabled(!viewModel.canSave)
        }
    }

    /// A small bar under the text box (it rises with the keyboard).
    private var photoButtonBar: some View {
        HStack {
            // PhotosPicker shows only the photo the user picks, so the app
            // does not need permission to read the whole photo library.
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Image(systemName: "photo")
                    .font(.title3)
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(Text("editor.imageButton"))
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 4)
        .background(AppColors.background)
    }

    private func loadPickedPhoto() {
        guard let pickedPhoto else { return }
        Task {
            // The photo arrives as raw data; UIImage turns it into a picture.
            if let data = try? await pickedPhoto.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                imageToReview = image
            }
            // Clear it so picking the same photo again still works.
            self.pickedPhoto = nil
        }
    }
}

#Preview {
    DuaEditorView(viewModel: DuaEditorViewModel(), onClose: {})
        .modelContainer(for: Dua.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
