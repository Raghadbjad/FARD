//
//  FARDWidget.swift
//  FARDWidget
//

import WidgetKit
import SwiftUI

/// The Home Screen widget: random duas and sunnahs from the user's own library.
/// Small: one text. Medium: a dua and a sunnah side by side.
/// Large: a short list of duas and sunnahs.
struct FARDWidget: Widget {
    let kind = "FARDWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetProvider()) { entry in
            WidgetContentView(entry: entry)
                .containerBackground(WidgetColors.background, for: .widget)
        }
        .configurationDisplayName("widget.name")
        .description("widget.description")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// Sample entries for the Xcode canvas only. Not real dua text.
#Preview(as: .systemMedium) {
    FARDWidget()
} timeline: {
    WidgetEntry(
        date: .now,
        duas: [WidgetItem(text: "نص دعاء من مكتبتك", isSunnah: false, isFavorite: true)],
        sunnahs: [WidgetItem(text: "نص سنة من مكتبتك", isSunnah: true, isFavorite: false)]
    )
}
