//
//  TodayView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The home tab: one of the user's own duas, picked at random once a day,
/// and the next reminder.
struct TodayView: View {
    /// Duas and sunnahs. Today's pick uses duas only;
    /// the next reminder can be either.
    @Query private var entries: [Dua]

    @State private var isAddSheetShown = false
    @State private var duaToEdit: Dua?

    var body: some View {
        // Read "now" once per redraw; the pick only changes when the day does.
        let now = Date.now

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                if let dua = TodayViewModel.dailyDua(from: entries.filter { $0.kind == .dua }, on: now) {
                    DailyDuaCard(dua: dua) { duaToEdit = dua }
                } else {
                    emptyCard
                }

                if let next = TodayViewModel.nextReminder(from: entries, after: now) {
                    NextReminderCard(dua: next.dua, date: next.date)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
        }
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel()) { isAddSheetShown = false }
        }
        .sheet(item: $duaToEdit) { dua in
            DuaEditorView(viewModel: DuaEditorViewModel(editing: dua)) { duaToEdit = nil }
        }
    }

    private var header: some View {
        HStack {
            appName
            Spacer()
            AddDuaButton { isAddSheetShown = true }
        }
        .padding(.bottom, 8)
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

    /// Shown before the first dua is saved.
    private var emptyCard: some View {
        Text("today.empty")
            .font(.body)
            .foregroundStyle(AppColors.mutedText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
    }
}

#Preview {
    TodayView()
        .modelContainer(for: Dua.self, inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
