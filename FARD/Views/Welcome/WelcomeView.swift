//
//  WelcomeView.swift
//  FARD
//

import SwiftUI

/// The first-launch screen from the design: the sparkle and the app name,
/// three short lines on what the app does, and a "Start" button.
/// Shown only once; RootView remembers that it was seen.
struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            sparkle
            Text("today.appName")
                .font(AppFonts.dua(size: 72, bold: true))
                .foregroundStyle(AppColors.primaryText)
                .padding(.top, 18)
            Text("welcome.tagline")
                .font(.body)
                .foregroundStyle(AppColors.mutedText)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.top, 8)
            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                feature("welcome.feature.save")
                feature("welcome.feature.remind")
                feature("welcome.feature.sunnah")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.bottom, 40)

            startButton
            Text("welcome.privacy")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .background(background)
    }

    /// The four-pointed sparkle over a soft blurred glow.
    private var sparkle: some View {
        ZStack {
            Circle()
                .fill(AppColors.accent.opacity(0.3))
                .frame(width: 80, height: 80)
                .blur(radius: 20)
            Image(systemName: "sparkle")
                .font(.system(size: 56))
                .foregroundStyle(AppColors.accent)
        }
        .frame(width: 96, height: 96)
        .accessibilityHidden(true)
    }

    private func feature(_ key: LocalizedStringKey) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkle")
                .font(.footnote)
                .foregroundStyle(AppColors.accent)
                .accessibilityHidden(true)
            Text(key)
                .font(.body)
                .foregroundStyle(AppColors.primaryText)
        }
    }

    private var startButton: some View {
        Button(action: onStart) {
            Text("welcome.start")
                .font(.headline)
                .foregroundStyle(AppColors.background)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(AppColors.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    /// A deep blue glow near the top, fading into the app background.
    private var background: some View {
        RadialGradient(
            colors: [Color(red: 0x13 / 255, green: 0x29 / 255, blue: 0x4A / 255), AppColors.background],
            center: UnitPoint(x: 0.5, y: 0.24),
            startRadius: 0,
            endRadius: 520
        )
        .ignoresSafeArea()
    }
}

#Preview {
    WelcomeView(onStart: {})
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
