//
//  LibraryView.swift
//  FARD
//

import SwiftUI

/// The user's saved duas. Built in v0.2.
struct LibraryView: View {
    var body: some View {
        PlaceholderScreen(title: "library.title")
    }
}

#Preview {
    LibraryView()
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
