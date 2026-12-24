//
//  ShareView.swift
//  FARDShare
//

import SwiftUI

/// The small screen shown inside the other app: check the text, then save it.
struct ShareView: View {
    @Bindable var viewModel: ShareViewModel
    let onCancel: () -> Void
    let onFinish: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.phase {
                case .loading:
                    ProgressView("share.loading")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .ready:
                    form
                case .saved:
                    ShareSavedView()
                }
            }
            .tint(ShareColors.accent)
            .foregroundStyle(ShareColors.primaryText)
            .background(ShareColors.background.ignoresSafeArea())
            .navigationTitle("share.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ShareColors.background, for: .navigationBar)
            .toolbar { toolbarButtons }
        }
        .tint(ShareColors.accent)
        .task(id: viewModel.phase) {
            guard viewModel.phase == .saved else { return }
            // Leave the check mark on screen long enough to be seen (or heard).
            try? await Task.sleep(for: .seconds(1.4))
            onFinish()
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Picker("share.kind", selection: $viewModel.isSunnah) {
                    Text("share.dua").tag(false)
                    Text("share.sunnah").tag(true)
                }
                .pickerStyle(.segmented)

                ShareTextBox(text: $viewModel.text, isSunnah: viewModel.isSunnah)

                if let notice = viewModel.notice {
                    Text(notice.message)
                        .font(.footnote)
                        .foregroundStyle(ShareColors.muted)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    @ToolbarContentBuilder
    private var toolbarButtons: some ToolbarContent {
        if viewModel.phase != .saved {
            ToolbarItem(placement: .cancellationAction) {
                Button("share.cancel", action: onCancel)
                    .foregroundStyle(ShareColors.muted)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("share.save") { viewModel.save() }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.canSave)
            }
        }
    }
}

private extension ShareViewModel.Notice {
    var message: LocalizedStringKey {
        switch self {
        case .checkImageText: "share.notice.checkImageText"
        case .noTextInImage: "share.notice.noTextInImage"
        case .checkXText: "share.notice.checkXText"
        case .noTextInXPost: "share.notice.noTextInXPost"
        case .xPostFailed: "share.notice.xPostFailed"
        case .linkOnly: "share.notice.linkOnly"
        case .nothing: "share.notice.nothing"
        case .saveFailed: "share.notice.saveFailed"
        }
    }
}
