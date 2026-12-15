//
//  SunnahsView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// Forgotten sunnahs the user wants to revive. The user writes them
/// with the same writing screen as duas, and can add a reminder.
/// On top: one of their sunnahs, picked at random once a day.
struct SunnahsView: View {
    /// Everything saved, newest first. We keep only the sunnahs below.
    @Query(sort: \Dua.createdAt, order: .reverse) private var entries: [Dua]

    @State private var isAddSheetShown = false
    @State private var sunnahToEdit: Dua?
    @State private var sunnahToRead: Dua?
    @State private var sunnahToDelete: Dua?

    private var sunnahs: [Dua] {
        entries.filter { $0.kind == .sunnah }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            if sunnahs.isEmpty {
                emptyState
                Spacer()
            } else {
                LibraryList(
                    duas: sunnahs,
                    onOpen: { sunnahToRead = $0 },
                    onEdit: { sunnahToEdit = $0 },
                    onDelete: { sunnahToDelete = $0 }
                ) {
                    dailySunnah
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel(kind: .sunnah)) { isAddSheetShown = false }
        }
        .sheet(item: $sunnahToEdit) { sunnah in
            DuaEditorView(viewModel: DuaEditorViewModel(editing: sunnah)) { sunnahToEdit = nil }
        }
        .fullScreenCover(item: $sunnahToRead) { sunnah in
            ReadView(entry: sunnah) { sunnahToRead = nil }
        }
        .deleteEntryDialog(for: $sunnahToDelete)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("sunnahs.title")
                    .font(.title.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Text("sunnahs.subtitle")
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
            Spacer()
            AddDuaButton(label: "sunnahs.add") { isAddSheetShown = true }
        }
    }

    /// Today's sunnah (same pick all day), then the title of the full list.
    private var dailySunnah: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let sunnah = TodayViewModel.dailyDua(from: sunnahs, on: .now) {
                DailyDuaCard(dua: sunnah) { sunnahToRead = sunnah }
            }
            Text("sunnahs.mine")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.bottom, 6)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text("sunnahs.empty.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
            Text("sunnahs.empty.message")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

#Preview {
    SunnahsView()
        .modelContainer(for: [Dua.self, DuaCollection.self], inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
