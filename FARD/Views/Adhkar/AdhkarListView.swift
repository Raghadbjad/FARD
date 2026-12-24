//
//  AdhkarListView.swift
//  FARD
//

import SwiftUI

/// The list page of one set: every dhikr in order, with a check on the
/// finished ones, and one button to start or continue.
struct AdhkarListView: View {
    let time: AdhkarTime
    let progress: AdhkarProgress
    let onOpen: (Int) -> Void
    let onClose: () -> Void

    var body: some View {
        let adhkar = AdhkarService.adhkar(for: time)

        VStack(alignment: .leading, spacing: 0) {
            closeButton
            header

            ScrollView {
                LazyVStack(spacing: 10) {
                    // The list never changes, so the position is a safe id.
                    ForEach(adhkar.indices, id: \.self) { index in
                        AdhkarRow(
                            dhikr: adhkar[index],
                            number: index + 1,
                            isDone: progress.isDone(index, in: time)
                        ) { onOpen(index) }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }

            startButton
        }
    }

    private var closeButton: some View {
        Button(action: onClose) {
            // "backward" points right in right-to-left, back to Home.
            Image(systemName: "chevron.backward")
                .font(.body.weight(.medium))
                .foregroundStyle(AppColors.mutedText)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("common.close"))
        .padding(.horizontal, 12)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(time.title)
                .font(.title.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
            AdhkarProgressLabel(time: time, progress: progress)
        }
        .padding(.horizontal, 24)
        .padding(.top, 4)
        .padding(.bottom, 18)
    }

    /// "Start", "Continue", or "Read again" when everything is done.
    private var startButton: some View {
        Button {
            if let next = progress.firstUnfinished(in: time) {
                onOpen(next)
            } else {
                progress.restart(time)
                onOpen(0)
            }
        } label: {
            Text(startTitle)
                .font(.headline)
                .foregroundStyle(AppColors.background)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(AppColors.accent, in: Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }

    private var startTitle: LocalizedStringKey {
        if progress.firstUnfinished(in: time) == nil { return "adhkar.again" }
        return progress.doneCount(in: time) == 0 ? "adhkar.start" : "adhkar.continue"
    }
}
