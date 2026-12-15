//
//  RemindersView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The answering-times switches on top, then all the duas and sunnahs
/// that have a reminder, each like an alarm row.
struct RemindersView: View {
    @Query(sort: \Dua.createdAt, order: .reverse) private var duas: [Dua]

    @State private var answeringTimes = AnsweringTimesViewModel()
    @State private var isAddSheetShown = false
    @State private var duaToEdit: Dua?

    /// The user's duas (not sunnahs), for the answering-time notifications.
    private var duaTexts: [String] {
        duas.filter { $0.kind == .dua }.map(\.text)
    }

    /// Only duas that ever had a reminder (on or off).
    private var duasWithReminders: [Dua] {
        duas.filter { $0.reminder != nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header

            Text("reminders.subtitle")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)

            ScrollView {
                LazyVStack(spacing: 12) {
                    AnsweringTimesSection(viewModel: answeringTimes, duaTexts: duaTexts)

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
