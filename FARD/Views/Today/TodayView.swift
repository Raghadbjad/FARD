//
//  TodayView.swift
//  FARD
//

import SwiftUI
import SwiftData

/// The home tab: a greeting, the morning and evening adhkar, today's dua and today's sunnah (picked at
/// random from the user's own, once a day), the next reminder, and
/// shortcuts to the user's collections.
struct TodayView: View {
    /// Duas and sunnahs together; each card picks from its own kind.
    @Query private var entries: [Dua]
    @Query(sort: \DuaCollection.createdAt) private var collections: [DuaCollection]
    @Query(sort: \Person.createdAt) private var people: [Person]

    /// Opens the library filtered to one collection (or to all of them).
    let onOpenCollection: (DuaCollection) -> Void
    let onShowAllCollections: () -> Void

    @State private var isAddSheetShown = false
    @State private var entryToOpen: Dua?
    @State private var isPeopleShown = false

    var body: some View {
        // Read "now" once per redraw; the picks only change when the day does.
        let now = Date.now
        let duas = entries.filter { $0.kind == .dua }
        let sunnahs = entries.filter { $0.kind == .sunnah }

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    header
                    Spacer()
                    QiblaButton()
                }
                GreetingView(date: now)

                AdhkarHomeSection(date: now)

                if let dua = TodayViewModel.dailyDua(from: duas, on: now) {
                    TodayCard(entry: dua) { entryToOpen = dua }
                } else {
                    emptyCard
                }

                if let sunnah = TodayViewModel.dailyDua(from: sunnahs, on: now) {
                    TodayCard(entry: sunnah) { entryToOpen = sunnah }
                }

                if let next = TodayViewModel.nextReminder(from: entries, after: now) {
                    NextReminderCard(dua: next.dua, date: next.date)
                }

                PeopleHomeSection(people: people) { isPeopleShown = true }

                if !collections.isEmpty { collectionsSection }

                addButton
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $isAddSheetShown) {
            DuaEditorView(viewModel: DuaEditorViewModel()) { isAddSheetShown = false }
        }
        .fullScreenCover(item: $entryToOpen) { entry in
            ReadView(entry: entry) { entryToOpen = nil }
        }
        .sheet(isPresented: $isPeopleShown) {
            PeopleView { isPeopleShown = false }
        }
    }

    /// The app name in Amiri with a small accent dot, and the tagline under it.
    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 0) {
                Text("today.appName")
                    .font(AppFonts.dua(size: 30, bold: true))
                    .foregroundStyle(AppColors.primaryText)
                // Decorative dot, not a word, so it is not in the string catalog.
                Text(verbatim: ".")
                    .font(AppFonts.dua(size: 30, bold: true))
                    .foregroundStyle(AppColors.accent)
                    .accessibilityHidden(true)
            }
            Text("today.tagline")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
        }
        .padding(.bottom, 12)
    }

    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("today.collections")
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button("today.allCollections", action: onShowAllCollections)
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
            ForEach(collections) { collection in
                CollectionRow(collection: collection) { onOpenCollection(collection) }
            }
        }
        .padding(.top, 8)
    }

    /// The big "Add a dua" button at the end, as in the design.
    private var addButton: some View {
        Button { isAddSheetShown = true } label: {
            Label("today.addDua", systemImage: "plus")
                .font(.title3)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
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
    TodayView(onOpenCollection: { _ in }, onShowAllCollections: {})
        .modelContainer(for: [Dua.self, DuaCollection.self, Person.self], inMemory: true)
        .background(AppColors.background)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
