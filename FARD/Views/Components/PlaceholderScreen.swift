//
//  PlaceholderScreen.swift
//  FARD
//

import SwiftUI

/// A simple screen with a title and a "coming soon" line.
/// Used by the tabs that are not built yet (v0.1). Each version replaces one.
struct PlaceholderScreen: View {
    let title: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                // Lets VoiceOver users jump between headings.
                .accessibilityAddTraits(.isHeader)

            Text("placeholder.comingSoon")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)

            Spacer()
        }
        // .leading means "right" in a right-to-left layout.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }
}

#Preview {
    PlaceholderScreen(title: "library.title")
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
