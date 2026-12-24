//
//  AdhkarFinishedView.swift
//  FARD
//

import SwiftUI

/// Shown after the last dhikr, when the whole set is done for today.
struct AdhkarFinishedView: View {
    let time: AdhkarTime
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(AppColors.accent)
                .frame(width: 88, height: 88)
                .overlay(Circle().stroke(AppColors.accent, lineWidth: 2))
                .accessibilityHidden(true)
            Text(time == .morning ? "adhkar.finished.morning" : "adhkar.finished.evening")
                .font(.title.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text("adhkar.finished.note")
                .font(.subheadline)
                .foregroundStyle(AppColors.mutedText)
            Spacer()
            Button(action: onClose) {
                Text("adhkar.backHome")
                    .font(.headline)
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(AppColors.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }
}
