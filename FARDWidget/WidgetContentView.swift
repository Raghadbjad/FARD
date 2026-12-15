//
//  WidgetContentView.swift
//  FARDWidget
//

import WidgetKit
import SwiftUI

/// Draws the widget for its size (small, medium or large).
struct WidgetContentView: View {
    let entry: WidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if entry.duas.isEmpty && entry.sunnahs.isEmpty {
                emptyView
            } else {
                switch family {
                case .systemSmall: smallView
                case .systemMedium: mediumView
                default: largeView
                }
            }
        }
        // The app is Arabic only, so the widget reads right to left too.
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }

    /// One text. It switches between a dua and a sunnah every 2 hours.
    @ViewBuilder
    private var smallView: some View {
        let hourStep = Calendar.current.component(.hour, from: entry.date) / 2
        let showSunnah = hourStep % 2 == 1 || entry.duas.isEmpty
        if showSunnah, let sunnah = entry.sunnahs.first {
            WidgetItemView(item: sunnah, textSize: 14, lineLimit: 5)
        } else if let dua = entry.duas.first {
            WidgetItemView(item: dua, textSize: 14, lineLimit: 5)
        }
    }

    /// A dua and a sunnah side by side, like the design.
    private var mediumView: some View {
        HStack(alignment: .top, spacing: 14) {
            if let dua = entry.duas.first {
                WidgetItemView(item: dua, textSize: 14, lineLimit: 4)
            }
            if !entry.duas.isEmpty && !entry.sunnahs.isEmpty {
                Rectangle()
                    .fill(WidgetColors.border)
                    .frame(width: 1)
            }
            if let sunnah = entry.sunnahs.first {
                WidgetItemView(item: sunnah, textSize: 14, lineLimit: 4)
            }
        }
    }

    /// A short list: up to 3 duas, then up to 2 sunnahs.
    private var largeView: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(entry.duas, id: \.self) { dua in
                WidgetItemView(item: dua, textSize: 13, lineLimit: 2)
            }
            if !entry.duas.isEmpty && !entry.sunnahs.isEmpty {
                Rectangle()
                    .fill(WidgetColors.border)
                    .frame(height: 1)
            }
            ForEach(entry.sunnahs, id: \.self) { sunnah in
                WidgetItemView(item: sunnah, textSize: 13, lineLimit: 2)
            }
            Spacer(minLength: 0)
        }
    }

    private var emptyView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("widget.appName")
                .font(WidgetColors.dua(size: 20))
                .foregroundStyle(WidgetColors.accent)
            Text("widget.empty")
                .font(.footnote)
                .foregroundStyle(WidgetColors.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// One dua or sunnah: a small label ("dua" or "sunnah") and the text in Amiri.
struct WidgetItemView: View {
    let item: WidgetItem
    let textSize: CGFloat
    let lineLimit: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(item.isSunnah ? "widget.sunnah" : "widget.dua")
                if item.isFavorite && !item.isSunnah {
                    Image(systemName: "heart.fill")
                        .accessibilityHidden(true)
                }
            }
            .font(.caption2)
            .foregroundStyle(WidgetColors.accent)

            Text(item.text)
                .font(WidgetColors.dua(size: textSize))
                .foregroundStyle(WidgetColors.primaryText)
                .lineLimit(lineLimit)
                .minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
