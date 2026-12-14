//
//  CollectionPicker.swift
//  FARD
//

import SwiftUI
import SwiftData

/// "Collections" in the writing screen: tap a collection to put the dua
/// in it (or take it out). Suggested names create a collection in one tap,
/// and "New" lets the user type any name.
struct CollectionPicker: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DuaCollection.createdAt) private var collections: [DuaCollection]
    @Bindable var viewModel: DuaEditorViewModel

    @State private var isNewNameShown = false
    @State private var newName = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("collections.title")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppColors.primaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(collections) { collection in
                        FilterPill(title: Text(collection.name), isSelected: viewModel.isSelected(collection)) {
                            viewModel.toggle(collection)
                        }
                    }
                    ForEach(DuaCollection.suggestedNames(excluding: collections), id: \.self) { name in
                        suggestionPill(name)
                    }
                    newPill
                }
            }
        }
        .padding(18)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.border))
        .collectionNameAlert("collections.new", isPresented: $isNewNameShown, name: $newName) { name in
            createAndSelect(named: name)
        }
    }

    /// A suggested name, drawn with a dashed border to show it is not created yet.
    private func suggestionPill(_ name: String) -> some View {
        Button {
            createAndSelect(named: name)
        } label: {
            Text(verbatim: "+ \(name)")
                .font(.subheadline)
                .foregroundStyle(AppColors.mutedText)
                .padding(.horizontal, 14)
                .frame(minHeight: 34)
                .overlay(Capsule().stroke(AppColors.border, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("collections.suggestionHint"))
    }

    private var newPill: some View {
        Button {
            newName = ""
            isNewNameShown = true
        } label: {
            Label("collections.new", systemImage: "plus")
                .font(.subheadline)
                .foregroundStyle(AppColors.accent)
                .padding(.horizontal, 14)
                .frame(minHeight: 34)
                .overlay(Capsule().stroke(AppColors.accentBorder))
        }
        .buttonStyle(.plain)
    }

    private func createAndSelect(named name: String) {
        // Reuse a collection with the same name instead of making a twin.
        if let existing = collections.first(where: { $0.name == name }) {
            if !viewModel.isSelected(existing) { viewModel.toggle(existing) }
            return
        }
        let collection = DuaCollection(name: name)
        modelContext.insert(collection)
        viewModel.toggle(collection)
    }
}
