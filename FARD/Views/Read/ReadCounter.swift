//
//  ReadCounter.swift
//  FARD
//

import SwiftUI

/// The repeat counter under the text: a big number and a small reset button.
struct ReadCounter: View {
    let count: Int
    let onReset: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            // A number format follows the app locale, so it shows Arabic digits.
            Text(count, format: .number)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(AppColors.primaryText)
                .contentTransition(.numericText())
                .animation(.snappy, value: count)
                .accessibilityLabel(Text("read.countLabel \(count)"))

            if count > 0 {
                Button(action: onReset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(AppColors.mutedText)
                        .frame(width: 36, height: 36)
                        .overlay(Circle().stroke(AppColors.border))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("read.reset"))
            }
        }
        .frame(height: 56)
    }
}
