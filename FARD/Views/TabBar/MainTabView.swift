//
//  MainTabView.swift
//  FARD
//

import SwiftUI
// Needed for @Query and for `persistentModelID` (Home opens a collection in the library).
import SwiftData

/// The root screen: shows the selected section with the tab bar under it.
struct MainTabView: View {
    @State private var selectedTab: AppTab = .today

    /// The library's search and filter live here, so Home can open
    /// the library already filtered to a collection.
    @State private var libraryViewModel = LibraryViewModel()

    /// Every saved dua and sunnah, only to keep the widget up to date.
    @Query(sort: \Dua.createdAt, order: .reverse) private var entries: [Dua]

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
        // Any add, edit, delete or heart changes these items, so the
        // widget file is rewritten. `initial: true` also writes it at launch.
        .onChange(of: WidgetDataService.items(from: entries), initial: true) { _, items in
            WidgetDataService.save(items)
        }
        // Prayer times change daily, so the answering-time reminders are
        // scheduled a few days ahead and topped up each time the app opens.
        .task {
            let duaTexts = entries.filter { $0.kind == .dua }.map(\.text)
            await AnsweringTimesViewModel.refresh(duaTexts: duaTexts)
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
