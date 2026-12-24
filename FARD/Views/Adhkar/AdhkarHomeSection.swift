//
//  AdhkarHomeSection.swift
//  FARD
//

import SwiftUI

/// The two adhkar cards on Home, side by side. The one that fits
/// the time of day has the highlighted border.
struct AdhkarHomeSection: View {
    let date: Date

    @State private var progress = AdhkarProgress()
    @State private var openedTime: AdhkarTime?
    @Environment(\.scenePhase) private var scenePhase

    private var currentTime: AdhkarTime {
        TodayViewModel.isMorning(date) ? .morning : .evening
    }

    var body: some View {
        HStack(spacing: 12) {
            ForEach(AdhkarTime.allCases) { time in
                AdhkarCard(time: time, progress: progress, isCurrent: time == currentTime) {
                    openedTime = time
                }
            }
        }
        .onAppear { progress.refresh() }
        // The day may have changed while the app was in the background.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { progress.refresh() }
        }
        // `initial: true` also covers opening the app from the notification.
        .onChange(of: AppRouter.shared.adhkarToOpen, initial: true) { _, time in
            guard let time else { return }
            openedTime = time
            AppRouter.shared.adhkarToOpen = nil
        }
        .fullScreenCover(item: $openedTime) { time in
            AdhkarView(time: time, progress: progress) { openedTime = nil }
        }
    }
}
