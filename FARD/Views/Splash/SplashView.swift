//
//  SplashView.swift
//  FARD
//

import SwiftUI

/// The opening screen from the design: rings and a soft glow around a lone
/// point (one person, alone), the app name, and the verse the name comes from.
struct SplashView: View {
    /// Starts false and turns true right away, to fade and grow things in.
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            SplashRings(isShown: isShown)
                .offset(y: -80)
                .accessibilityHidden(true)

            VStack(spacing: 14) {
                Spacer()
                appName
                verse
                Spacer().frame(height: 70)
            }
            .opacity(isShown ? 1 : 0)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 1.4)) {
                isShown = true
            }
        }
    }

    private var appName: some View {
        VStack(spacing: 6) {
            Text("today.appName")
                .font(AppFonts.dua(size: 30, bold: true))
                .foregroundStyle(AppColors.primaryText)

            HStack(spacing: 12) {
                line
                Text("splash.latinName")
                    .font(.caption.weight(.medium))
                    .kerning(8)
                    .foregroundStyle(AppColors.accent)
                line
            }
            .accessibilityHidden(true)
        }
    }

    private var line: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 30, height: 1)
    }

    private var verse: some View {
        VStack(spacing: 8) {
            // The verse text is kept exactly as the user provided it.
            Text("splash.verse")
                .font(AppFonts.dua(size: 22, bold: true))
                .foregroundStyle(AppColors.primaryText)
            Text("splash.verseReference")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
        }
        .multilineTextAlignment(.center)
        .padding(.top, 20)
    }
}

#Preview {
    SplashView()
        .environment(\.layoutDirection, .rightToLeft)
}
