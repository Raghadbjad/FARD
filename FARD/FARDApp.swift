//
//  FARDApp.swift
//  FARD
//
//  Created by Raghad on 01/06/1448 AH.
//

import SwiftUI
import SwiftData

@main
struct FARDApp: App {
    /// Connects the notification delegate, so reminders also show
    /// while the app is open.
    @UIApplicationDelegateAdaptor(NotificationDelegate.self) private var notificationDelegate

    init() {
        // Fonts must be registered before any screen tries to use Amiri.
        AppFonts.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // The app is Arabic only, so it is always right-to-left,
                // even when the phone itself is set to English.
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, AppLocale.arabic)
                // The design is dark only.
                .preferredColorScheme(.dark)
        }
        // Creates (or opens) the on-device database for saved duas.
        // Every view inside the app can now read and save duas.
        .modelContainer(for: [Dua.self, DuaCollection.self, Person.self])
    }
}
