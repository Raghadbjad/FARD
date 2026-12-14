//
//  TodayView.swift
//  FARD
//

import SwiftUI
// Needed for `.modelContainer` in the preview below.
import SwiftData

/// The home tab. In v0.3 it will show the daily dua; for now the header
/// with the app name and the "+" button that adds a dua.
struct TodayView: View {
    @State private var isAddSheetShown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                appName
                Spacer()
                AddDuaButton { isAddSheetShown = true }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            PlaceholderScreen(title: "today.title")
        }
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel()) { isAddSheetShown = false }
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
        .modelContainer(for: Dua.self, inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
}
