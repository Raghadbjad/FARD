//
//  TodayCard.swift
//  FARD
//

import SwiftUI

/// The big card on Home: today's dua (or sunnah), where it is from,
/// when it was added, and a button to open it. The whole card opens it too.
struct TodayCard: View {
    let entry: Dua
    let onOpen: () -> Void

    private var isDua: Bool { entry.kind == .dua }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                label
                Spacer()
                // Favorites are for duas only.
                if isDua {
                    FavoriteButton(entry: entry)
                        .padding(.vertical, -12)
                }
            }

            Text(entry.text)
                .font(AppFonts.dua(size: isDua ? 26 : 22))
                .foregroundStyle(AppColors.primaryText)
                .lineSpacing(10)
                .lineLimit(8)
                .frame(maxWidth: .infinity, alignment: .leading)

            details

            Divider().overlay(AppColors.border)

            openButton
        }
        .padding(20)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 20))
        // The highlighted border from the design marks the main card.
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.accentBorder))
        // A tap anywhere on the card opens it. The heart and the open row
        // are buttons, so they still win when tapped directly.
        .contentShape(RoundedRectangle(cornerRadius: 20))
        .onTapGesture(perform: onOpen)
    }

    /// A small dot and "Today's dua" (or "Today's sunnah").
    private var label: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(AppColors.accent)
                .frame(width: 5, height: 5)
                .accessibilityHidden(true)
            Text(isDua ? "today.dailyDuaLabel" : "today.dailySunnahLabel")
        }
        .font(.footnote)
        .foregroundStyle(AppColors.accent)
    }

    /// "From «collection» · added 3 weeks ago". The collection part is
    /// shown only when the dua is in one.
    private var details: some View {
        HStack(spacing: 6) {
            if let collection = entry.collections.first {
                Text("today.fromCollection \(collection.name)")
                Text(verbatim: "·")
                    .accessibilityHidden(true)
            }
            Text("today.addedAgo \(entry.createdAt, format: .relative(presentation: .named))")
        }
        .font(.footnote)
        .foregroundStyle(AppColors.mutedText)
        .lineLimit(1)
    }

    private var openButton: some View {
        Button(action: onOpen) {
            HStack {
                Text(isDua ? "today.openDua" : "today.openSunnah")
                    .font(.title3)
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                // "forward" points left in right-to-left, toward the next screen.
                Image(systemName: "chevron.forward")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(AppColors.border))
                    .accessibilityHidden(true)
            }
            // Makes the whole row tappable, not only the text.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
