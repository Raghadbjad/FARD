//
//  RemindersView.swift
//  FARD
//

import SwiftUI

/// All dua reminders. Built in v0.4.
struct RemindersView: View {
    var body: some View {
        PlaceholderScreen(title: "reminders.title")
    }
}

#Preview {
    RemindersView()
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
