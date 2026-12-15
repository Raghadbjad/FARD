//
//  RootView.swift
//  FARD
//

import SwiftUI

/// Shows the splash screen for a moment, then the app.
/// On the very first launch, the welcome screen comes after the splash.
struct RootView: View {
    @State private var isSplashShown = true
    /// Saved on the device, so the welcome screen shows only once.
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    /// How long the splash stays on screen.
    private let splashDuration: Duration = .seconds(2.4)

    var body: some View {
        ZStack {
            MainTabView()

            if !hasSeenWelcome {
                WelcomeView {
                    withAnimation(.easeInOut(duration: 0.4)) { hasSeenWelcome = true }
                }
                .transition(.opacity)
                .zIndex(0.5)
            }

            if isSplashShown {
                SplashView()
                    .transition(.opacity)
                    // Keep the splash above the app while it fades out.
                    .zIndex(1)
            }
        }
        .task {
            try? await Task.sleep(for: splashDuration)
            withAnimation(.easeInOut(duration: 0.6)) {
                isSplashShown = false
            }
        }
    }
}
