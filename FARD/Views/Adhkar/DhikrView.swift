//
//  DhikrView.swift
//  FARD
//

import SwiftUI

/// One dhikr on its own, big and clear, with its counter.
/// Tap anywhere to count. When it is complete, the next one opens by itself.
struct DhikrView: View {
    let time: AdhkarTime
    let index: Int
    let progress: AdhkarProgress
    /// Asks the parent to open another dhikr by its position.
    let onMove: (Int) -> Void
    let onClose: () -> Void

    /// The short wait before the next dhikr. Kept so it can be cancelled.
    @State private var moveTask: Task<Void, Never>?

    private var adhkar: [Dhikr] { AdhkarService.adhkar(for: time) }
    private var count: Int { progress.count(of: index, in: time) }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            AdhkarProgressLine(fraction: Double(index + 1) / Double(max(adhkar.count, 1)))
                .padding(.horizontal, 24)
                .padding(.top, 8)

            if adhkar.indices.contains(index) {
                text(of: adhkar[index])
                DhikrCounter(
                    dhikr: adhkar[index],
                    count: count,
                    canGoBack: index > 0,
                    onCount: countOne,
                    onPrevious: { onMove(index - 1) },
                    onNext: { onMove(index + 1) }
                )
            }
        }
        .padding(.bottom, 16)
        // Tapping anywhere counts, so the eyes can stay on the text.
        .contentShape(Rectangle())
        .onTapGesture(perform: countOne)
        .sensoryFeedback(.increase, trigger: count)
        // If the user leaves during the short wait, do not move them.
        .onDisappear { moveTask?.cancel() }
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.medium))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("common.close"))
            Spacer()
            Text("adhkar.position \(index + 1) \(adhkar.count)")
                .font(.footnote)
                .padding(.trailing, 8)
        }
        // On top of the row, so the title stays centered on the screen.
        .overlay { Text(time.title).font(.footnote) }
        .foregroundStyle(AppColors.mutedText)
        .padding(.horizontal, 16)
    }

    /// The text in the middle. Long ones (or a large text size) can scroll.
    private func text(of dhikr: Dhikr) -> some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    if let title = dhikr.title {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(AppColors.accent)
                            .accessibilityAddTraits(.isHeader)
                    }
                    Text(dhikr.text)
                        .font(AppFonts.dua(size: fontSize(for: dhikr.text)))
                        .foregroundStyle(AppColors.primaryText)
                        .lineSpacing(12)
                        .multilineTextAlignment(.center)
                    if let source = dhikr.source {
                        Text(source)
                            .font(.footnote)
                            .foregroundStyle(AppColors.mutedText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 16)
                // At least the full height, so short texts sit in the middle.
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Longer texts are a little smaller, so most fit without scrolling.
    private func fontSize(for text: String) -> CGFloat {
        switch text.count {
        case ...60: 34
        case ...130: 29
        case ...230: 25
        default: 22
        }
    }

    private func countOne() {
        guard !progress.isDone(index, in: time) else {
            // Already complete: a tap moves on right away.
            moveTask?.cancel()
            onMove(index + 1)
            return
        }
        progress.addOne(to: index, in: time)
        guard progress.isDone(index, in: time) else { return }

        // Wait a moment, so the user sees the full ring first.
        moveTask = Task {
            try? await Task.sleep(for: .seconds(0.5))
            guard !Task.isCancelled else { return }
            onMove(index + 1)
        }
    }
}
