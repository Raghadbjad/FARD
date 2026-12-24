//
//  ShareSavedView.swift
//  FARDShare
//

import SwiftUI

/// Shown for a moment after saving, before going back to the other app.
struct ShareSavedView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(ShareColors.accent)
                .accessibilityHidden(true)
            Text("share.saved")
                .font(.headline)
            Text("share.savedDetail")
                .font(.subheadline)
                .foregroundStyle(ShareColors.muted)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // The screen changes by itself, so tell VoiceOver users about it.
        .onAppear {
            AccessibilityNotification.Announcement(String(localized: "share.saved")).post()
        }
    }
}
