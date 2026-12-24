//
//  QiblaDial.swift
//  FARD
//

import SwiftUI

/// The round compass. The dial turns with the phone, and the Kaaba mark
/// sits at the qibla. The fixed pointer on top is where the phone points.
struct QiblaDial: View {
    /// Where the phone points, in degrees from north.
    let heading: Double
    let qibla: Double
    let isAligned: Bool

    private let size: CGFloat = 280

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "arrowtriangle.down.fill")
                .font(.title3)
                .foregroundStyle(isAligned ? AppColors.accent : AppColors.mutedText)

            ZStack {
                Circle().fill(AppColors.card)
                Circle().stroke(isAligned ? AppColors.accent : AppColors.border, lineWidth: isAligned ? 3 : 1)
                dial.rotationEffect(.degrees(-heading))
            }
            .frame(width: size, height: size)
        }
        .animation(.easeOut(duration: 0.2), value: heading)
        .animation(.easeOut(duration: 0.2), value: isAligned)
        // A compass is never mirrored, even in a right-to-left app.
        .environment(\.layoutDirection, .leftToRight)
        // The text under the dial says the same thing for VoiceOver.
        .accessibilityHidden(true)
    }

    private var dial: some View {
        ZStack {
            // One small line every 15 degrees, a longer one every 90.
            ForEach(0..<24, id: \.self) { index in
                Capsule()
                    .fill(index % 6 == 0 ? AppColors.mutedText : AppColors.accentBorder)
                    .frame(width: 2, height: index % 6 == 0 ? 14 : 8)
                    .offset(y: -size / 2 + 16)
                    .rotationEffect(.degrees(Double(index) * 15))
            }
            Text("qibla.north")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(AppColors.mutedText)
                .offset(y: -size / 2 + 38)

            // A line from the center to the Kaaba mark.
            Group {
                Capsule()
                    .fill(AppColors.accent)
                    .frame(width: 3, height: 62)
                    .offset(y: -31)
                KaabaMark()
                    .offset(y: -84)
            }
            .rotationEffect(.degrees(qibla))

            Circle().fill(AppColors.accent).frame(width: 10, height: 10)
        }
    }
}

/// A simple drawing of the Kaaba: a dark square with a light band.
struct KaabaMark: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(AppColors.background)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(AppColors.accent)
                    .frame(height: 4)
                    .padding(.top, 9)
            }
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(AppColors.accent, lineWidth: 2))
            .frame(width: 36, height: 36)
    }
}
