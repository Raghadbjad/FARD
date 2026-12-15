//
//  CollectionRow.swift
//  FARD
//

import SwiftUI

/// One collection on Home: its first letter in a small box,
/// its name, and how many duas it has.
struct CollectionRow: View {
    let collection: DuaCollection
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 14) {
                Text(String(collection.name.prefix(1)))
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 44, height: 44)
                    .background(AppColors.border, in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)

                Text(collection.name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)

                Spacer()

                // A number format follows the app locale, so it shows Arabic digits.
                Text(collection.duas.count, format: .number)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.mutedText)
            }
            .padding(12)
            .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
