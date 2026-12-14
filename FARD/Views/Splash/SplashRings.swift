//
//  SplashRings.swift
//  FARD
//

import SwiftUI

/// The picture in the middle of the splash: thin rings, a soft glow,
/// and a small point with its shadow in the center.
struct SplashRings: View {
    let isShown: Bool

    var body: some View {
        ZStack {
            // Outer rings: very faint, the outermost one dashed.
            Circle()
                .stroke(AppColors.border, style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
                .frame(width: 460, height: 460)
            Circle()
                .stroke(AppColors.border.opacity(0.8), lineWidth: 1)
                .frame(width: 340, height: 340)

            // Dark disc behind the glow.
            Circle()
                .fill(Color.black.opacity(0.35))
                .frame(width: 210, height: 210)

            // The soft glow, light in the middle and fading out.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.accent.opacity(0.9), AppColors.accent.opacity(0.25), .clear],
                        center: .center,
                        startRadius: 2,
                        endRadius: 95
                    )
                )
                .frame(width: 190, height: 190)
                .scaleEffect(isShown ? 1 : 0.6)
                .opacity(isShown ? 1 : 0)

            Circle()
                .stroke(AppColors.background.opacity(0.25), lineWidth: 1)
                .frame(width: 125, height: 125)
            Circle()
                .stroke(AppColors.background.opacity(0.25), lineWidth: 1)
                .frame(width: 100, height: 100)

            centerPoint
        }
    }

    /// A small light point on a dark base, with a long shadow.
    private var centerPoint: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: 60, height: 12)
                .rotationEffect(.degrees(35))
                .offset(x: 22, y: 16)
            Ellipse()
                .fill(AppColors.background)
                .frame(width: 34, height: 12)
            Circle()
                .fill(AppColors.primaryText)
                .frame(width: 11, height: 11)
                .offset(y: -6)
        }
    }
}
