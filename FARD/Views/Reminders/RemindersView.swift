//
//  RemindersView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The adhkar reminders and the answering times on top, then every dua or sunnah that has a
/// reminder or an answering time, each like an alarm row.
struct RemindersView: View {
    @Query(sort: \Dua.createdAt, order: .reverse) private var duas: [Dua]

    @State private var isAddSheetShown = false
    @State private var duaToEdit: Dua?

    /// Only entries that ever had a reminder (on or off) or an answering time.
    private var duasWithReminders: [Dua] {
        duas.filter { $0.reminder != nil || !$0.answeringTimes.isEmpty }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header

            Text("reminders.subtitle")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)

            ScrollView {
                LazyVStack(spacing: 12) {
                    AdhkarReminderSection()
                    AnsweringTimesSection(duas: duas)

                    if duasWithReminders.isEmpty {
                        emptyState
                    }
                    ForEach(duasWithReminders) { dua in
                        ReminderRow(dua: dua) { duaToEdit = dua }
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel()) { isAddSheetShown = false }
        }
        .sheet(item: $duaToEdit) { dua in
            DuaEditorView(viewModel: DuaEditorViewModel(editing: dua)) { duaToEdit = nil }
        }
    }

    private var header: some View {
        HStack {
            Text("reminders.title")
                .font(.title.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            AddDuaButton { isAddSheetShown = true }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text("reminders.empty.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
            Text("reminders.empty.message")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}

#Preview {
    RemindersView()
        .modelContainer(for: Dua.self, inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
