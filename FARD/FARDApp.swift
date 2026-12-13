//
//  FARDApp.swift
//  FARD
//
//  Created by Raghad on 01/06/1448 AH.
//

import SwiftUI

@main
struct FARDApp: App {
    init() {
        // Fonts must be registered before any screen tries to use Amiri.
        AppFonts.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                // The app is Arabic only, so it is always right-to-left,
                // even when the phone itself is set to English.
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                // The design is dark only.
                .preferredColorScheme(.dark)
        }
    }
}
