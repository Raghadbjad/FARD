//
//  AdhkarProgressLabel.swift
//  FARD
//

import SwiftUI

/// "4 of 21" with a thin line under it. Before starting it shows
/// only how many adhkar there are, and "Done" at the end.
struct AdhkarProgressLabel: View {
    let time: AdhkarTime
    let progress: AdhkarProgress

    var body: some View {
        let total = AdhkarService.adhkar(for: time).count
        let done = progress.doneCount(in: time)

        VStack(alignment: .leading, spacing: 8) {
            label(done: done, total: total)
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
            AdhkarProgressLine(fraction: total == 0 ? 0 : Double(done) / Double(total))
        }
    }

    private func label(done: Int, total: Int) -> Text {
        if done == 0 { return Text("adhkar.total \(total)") }
        if done == total { return Text("adhkar.allDone") }
        return Text("adhkar.position \(done) \(total)")
    }
}

/// A thin line that fills from the right (the app is right-to-left).
struct AdhkarProgressLine: View {
    /// From 0 (empty) to 1 (full).
    let fraction: Double

    var body: some View {
        Capsule()
            .fill(AppColors.border)
            .frame(height: 4)
            .overlay {
                GeometryReader { proxy in
                    Capsule()
                        .fill(AppColors.accent)
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .animation(.snappy, value: fraction)
            // The number next to it already says the same thing.
            .accessibilityHidden(true)
    }
}
