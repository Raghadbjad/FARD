//
//  TodayView.swift
//  FARD
//

import SwiftUI

/// The home tab. In v0.3 it will show the daily dua; for now only the header.
struct TodayView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            appName
                .padding(.horizontal, 24)
                .padding(.top, 16)

            PlaceholderScreen(title: "today.title")
        }
    }

    /// The app name in Amiri, with a small accent dot after it, like the Figma design.
    private var appName: some View {
        HStack(spacing: 0) {
            Text("today.appName")
                .font(AppFonts.dua(size: 32, bold: true))
                .foregroundStyle(AppColors.primaryText)

            // Decorative dot, not a word, so it is not in the string catalog.
            Text(verbatim: ".")
                .font(AppFonts.dua(size: 32, bold: true))
                .foregroundStyle(AppColors.accent)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    TodayView()
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
