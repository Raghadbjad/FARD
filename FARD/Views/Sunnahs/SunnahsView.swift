//
//  SunnahsView.swift
//  FARD
//

import SwiftUI

/// Forgotten sunnahs. Built in v0.5.
struct SunnahsView: View {
    var body: some View {
        PlaceholderScreen(title: "sunnahs.title")
    }
}

#Preview {
    SunnahsView()
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
