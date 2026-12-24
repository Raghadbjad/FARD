//
//  QiblaButton.swift
//  FARD
//

import SwiftUI

/// The small "Qibla" button at the top of Home. It opens the compass.
struct QiblaButton: View {
    @State private var isQiblaShown = false

    var body: some View {
        Button { isQiblaShown = true } label: {
            Label("qibla.title", systemImage: "location.north.line")
                .font(.subheadline)
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(AppColors.card, in: Capsule())
                .overlay(Capsule().stroke(AppColors.border))
        }
        .buttonStyle(.plain)
        .fullScreenCover(isPresented: $isQiblaShown) {
            QiblaView { isQiblaShown = false }
        }
    }
}
