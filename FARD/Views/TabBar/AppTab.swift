//
//  AppTab.swift
//  FARD
//

import SwiftUI

/// The four main sections of the app, in the order they appear in the tab bar.
/// Because the app is right-to-left, the first case shows on the right.
enum AppTab: CaseIterable, Identifiable {
    case today
    case library
    case sunnahs
    case reminders

    // Identifiable lets us use the tabs directly in a ForEach.
    var id: Self { self }

    /// The tab label. The key points to the Arabic text in Localizable.xcstrings.
    var title: LocalizedStringKey {
        switch self {
        case .today: "tab.today"
        case .library: "tab.library"
        case .sunnahs: "tab.sunnahs"
        case .reminders: "tab.reminders"
        }
    }
}
