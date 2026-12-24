//
//  AdhkarCard.swift
//  FARD
//

import SwiftUI

/// One of the two adhkar cards on Home: an icon, the name,
/// and how much of it was read today.
struct AdhkarCard: View {
    let time: AdhkarTime
    let progress: AdhkarProgress
    let isCurrent: Bool
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: time.icon)
                    .font(.title3)
                    .foregroundStyle(AppColors.accent)
                    .frame(height: 26)
                    .accessibilityHidden(true)
                Text(time.title)
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                AdhkarProgressLabel(time: time, progress: progress)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isCurrent ? AppColors.accentBorder : AppColors.border)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
