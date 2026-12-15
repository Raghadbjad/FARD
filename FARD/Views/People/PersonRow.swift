//
//  PersonRow.swift
//  FARD
//

import SwiftUI

/// One person in the list: the name and the intention.
struct PersonRow: View {
    let person: Person

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(person.name)
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
            if !person.intention.isEmpty {
                Text(person.intention)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
        // Lets a tap on empty space inside the card count as a tap on the card.
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
