//
//  EmptyLibraryView.swift
//  FARD
//

import SwiftUI

/// Shown in the library when there is nothing to list.
struct EmptyLibraryView: View {
    /// true: the library has no duas at all.
    /// false: there are duas, but the search or filter hides them all.
    let isLibraryEmpty: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text(isLibraryEmpty ? "library.empty.title" : "library.noResults")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)

            if isLibraryEmpty {
                Text("library.empty.message")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}
