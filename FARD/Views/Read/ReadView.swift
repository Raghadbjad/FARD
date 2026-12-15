//
//  ReadView.swift
//  FARD
//

import SwiftUI

/// The reading screen: one dua (or sunnah) on its own, big and clear,
/// with the soft glow from the design, and a counter for repeating it.
/// Tap anywhere (or the big button) to count one more.
struct ReadView: View {
    let entry: Dua
    let onClose: () -> Void

    /// How many times the user repeated it. Starts from zero each time.
    @State private var count = 0
    @State private var isEditorShown = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Spacer(minLength: 24)

            ScrollView {
                VStack(spacing: 28) {
                    // A small decorative star, as in the design.
                    Image(systemName: "sparkle")
                        .font(.title2)
                        .foregroundStyle(AppColors.accent)
                        .accessibilityHidden(true)

                    Text(entry.text)
                        .font(AppFonts.dua(size: 30))
                        .foregroundStyle(AppColors.primaryText)
                        .lineSpacing(14)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 28)
            }
            .scrollBounceBehavior(.basedOnSize)

            ReadCounter(count: count, onReset: { count = 0 })
                .padding(.vertical, 16)

            bottomBar
        }
        .padding(.bottom, 12)
        .background(background)
        // Tapping anywhere counts, so the eyes can stay on the text.
        .contentShape(Rectangle())
        .onTapGesture { count += 1 }
        .sensoryFeedback(.increase, trigger: count)
        .sheet(isPresented: $isEditorShown) {
            DuaEditorView(viewModel: DuaEditorViewModel(editing: entry)) { isEditorShown = false }
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppColors.mutedText)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(Text("common.close"))
            Spacer()
            if let collection = entry.collections.first {
                Text(collection.name)
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
            Spacer()
            // Keeps the title centered (same width as the close button).
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 16)
    }

    /// Edit on one side, the big count button in the middle, the heart on the other.
    private var bottomBar: some View {
        HStack(spacing: 16) {
            Button { isEditorShown = true } label: {
                Image(systemName: "pencil")
                    .font(.body)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 56, height: 56)
                    .overlay(Circle().stroke(AppColors.border))
            }
            .accessibilityLabel(Text("action.edit"))

            Button { count += 1 } label: {
                Text("read.count")
                    .font(.headline)
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(AppColors.accent, in: Capsule())
            }

            if entry.kind == .dua {
                FavoriteButton(entry: entry)
                    .frame(width: 56, height: 56)
                    .overlay(Circle().stroke(AppColors.border))
            } else {
                Color.clear.frame(width: 56, height: 56)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
    }

    /// The dark background with a soft glow at the top (kept from the design).
    private var background: some View {
        ZStack {
            AppColors.background
            RadialGradient(
                colors: [AppColors.accent.opacity(0.18), .clear],
                center: .top, startRadius: 0, endRadius: 420
            )
        }
        .ignoresSafeArea()
    }
}
