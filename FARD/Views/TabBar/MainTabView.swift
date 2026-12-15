//
//  MainTabView.swift
//  FARD
//

import SwiftUI
// Needed for `persistentModelID` when Home opens a collection in the library.
import SwiftData

/// The root screen: shows the selected section with the tab bar under it.
struct MainTabView: View {
    @State private var selectedTab: AppTab = .today

    /// The library's search and filter live here, so Home can open
    /// the library already filtered to a collection.
    @State private var libraryViewModel = LibraryViewModel()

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
        case .today:
            TodayView(
                onOpenCollection: { collection in
                    libraryViewModel.filter = .collection(collection.persistentModelID)
                    selectedTab = .library
                },
                onShowAllCollections: {
                    libraryViewModel.filter = .all
                    selectedTab = .library
                }
            )
        case .library: LibraryView(viewModel: libraryViewModel)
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
