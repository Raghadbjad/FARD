//
//  AdhkarView.swift
//  FARD
//

import SwiftUI

/// The full screen for one set of adhkar. It moves between three steps:
/// the list, one dhikr on its own, and the "finished" screen.
struct AdhkarView: View {
    let time: AdhkarTime
    let progress: AdhkarProgress
    let onClose: () -> Void

    private enum Step: Equatable {
        case list
        case reading(Int)
        case finished
    }

    @State private var step: Step = .list

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AdhkarBackground(time: time))
            .animation(.easeInOut(duration: 0.25), value: step)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .list:
            AdhkarListView(
                time: time,
                progress: progress,
                onOpen: { step = .reading($0) },
                onClose: onClose
            )
        case .reading(let index):
            DhikrView(
                time: time,
                index: index,
                progress: progress,
                onMove: { move(to: $0) },
                onClose: { step = .list }
            )
            // A new id for each dhikr, so its scroll position starts from the top.
            .id(index)
            .transition(.opacity)
        case .finished:
            AdhkarFinishedView(time: time, onClose: onClose)
        }
    }

    /// Goes to another dhikr. After the last one: the finished screen if all
    /// are done, or the list, so the user sees what was skipped.
    private func move(to index: Int) {
        if AdhkarService.adhkar(for: time).indices.contains(index) {
            step = .reading(index)
        } else {
            step = progress.firstUnfinished(in: time) == nil ? .finished : .list
        }
    }
}

/// The dark background with a soft glow: from the top in the morning,
/// from the bottom in the evening.
struct AdhkarBackground: View {
    let time: AdhkarTime

    var body: some View {
        ZStack {
            AppColors.background
            RadialGradient(
                colors: [AppColors.accent.opacity(time == .morning ? 0.18 : 0.13), .clear],
                center: time == .morning ? .top : .bottom,
                startRadius: 0,
                endRadius: 420
            )
        }
        .ignoresSafeArea()
    }
}
