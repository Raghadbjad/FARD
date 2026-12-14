//
//  RootView.swift
//  FARD
//

import SwiftUI

/// Shows the splash screen for a moment, then the app.
struct RootView: View {
    @State private var isSplashShown = true

    /// How long the splash stays on screen.
    private let splashDuration: Duration = .seconds(2.4)

    var body: some View {
        ZStack {
            MainTabView()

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
