//
//  PersonRow.swift
//  FARD
//

import SwiftUI

/// One person in the list: the name, the intention, when the user last
/// prayed for them, and a check button to tap after praying.
struct PersonRow: View {
    let person: Person
    /// Changes on every tap, to play the haptic and the bounce.
    @State private var prayedTaps = 0

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(person.name)
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                if !person.intention.isEmpty {
                    Text(person.intention)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.accent)
                }
                status
                    .font(.footnote)
                    .foregroundStyle(AppColors.mutedText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !person.isAnswered { prayedButton }
        }
        .padding(16)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.border))
        // Lets a tap on empty space inside the card count as a tap on the card.
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var status: some View {
        if let answeredAt = person.answeredAt {
            Text("people.answeredOn \(answeredAt, format: .relative(presentation: .named))")
        } else if let lastPrayedAt = person.lastPrayedAt {
            Text("people.lastPrayed \(lastPrayedAt, format: .relative(presentation: .named))")
        } else {
            Text("people.neverPrayed")
        }
    }

    /// A round check with the count under it.
    private var prayedButton: some View {
        Button {
            person.markPrayed()
            prayedTaps += 1
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .background(AppColors.accent.opacity(0.12), in: Circle())
                    .overlay(Circle().stroke(AppColors.accentBorder))
                    .symbolEffect(.bounce, value: prayedTaps)
                Text(person.prayedCount, format: .number)
                    .font(.caption2)
                    .contentTransition(.numericText())
            }
            .foregroundStyle(AppColors.accent)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: prayedTaps)
        .accessibilityLabel(Text("people.prayedButton"))
        .accessibilityValue(Text("people.prayedCount \(person.prayedCount)"))
    }
}
