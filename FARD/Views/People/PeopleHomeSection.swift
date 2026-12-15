//
//  PeopleHomeSection.swift
//  FARD
//

import SwiftUI

/// "People I pray for" on Home: the three who waited longest,
/// or a button to add the first name.
struct PeopleHomeSection: View {
    /// Still being prayed for, already sorted (longest wait first).
    let people: [Person]
    let onShowAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("people.title")
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button("people.showAll", action: onShowAll)
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }

            if people.isEmpty {
                addFirstButton
            } else {
                ForEach(people.prefix(3)) { person in
                    PersonRow(person: person)
                        .onTapGesture(perform: onShowAll)
                }
            }
        }
        .padding(.top, 8)
    }

    private var addFirstButton: some View {
        Button(action: onShowAll) {
            Label("people.homeEmpty", systemImage: "plus")
                .font(.subheadline)
                .foregroundStyle(AppColors.accent)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
        }
        .buttonStyle(.plain)
    }
}
