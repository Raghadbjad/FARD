//
//  MainTabView.swift
//  FARD
//

import SwiftUI

/// The root screen: shows the selected section with the tab bar under it.
struct MainTabView: View {
    @State private var selectedTab: AppTab = .today

    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            currentScreen
        }
        // safeAreaInset keeps the screen content above the tab bar,
        // so nothing is hidden behind it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FardTabBar(selectedTab: $selectedTab)
        }
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch selectedTab {
        case .today: TodayView()
        case .library: LibraryView()
        case .sunnahs: SunnahsView()
        case .reminders: RemindersView()
        }
    }
}

#Preview {
    MainTabView()
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
