//
//  AddDuaButton.swift
//  FARD
//

import SwiftUI

/// The round light-blue "+" button from the design. It opens the add sheet.
struct AddDuaButton: View {
    /// What VoiceOver says, e.g. "Add dua" or "Add sunnah".
    var label: LocalizedStringKey = "library.add"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppColors.background)
                .frame(width: 44, height: 44)
                .background(AppColors.accent, in: Circle())
        }
        // The icon has no text, so VoiceOver needs a label.
        .accessibilityLabel(Text(label))
    }
}
