//
//  WidgetDataService.swift
//  FARD
//

import Foundation
import WidgetKit

/// Shares the saved duas and sunnahs with the Home Screen widget.
///
/// The widget runs as its own small program and cannot open the app's
/// database. So the app writes a small file with the texts into a folder
/// both can read (the App Group), and the widget reads that file.
enum WidgetDataService {
    /// Must match the App Group chosen in Signing & Capabilities,
    /// on both the FARD and FARDWidget targets.
    static let appGroupID = "group.com.raghad.fard"

    /// One saved text, as the widget needs it.
    /// The widget has a copy of this struct with the same fields.
    struct Item: Codable, Equatable {
        let text: String
        let isSunnah: Bool
        let isFavorite: Bool
    }

    /// The file inside the shared folder, or nil if the App Group is not set up.
    private static var fileURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent("widget-items.json")
    }

    /// The widget's view of the saved entries.
    static func items(from entries: [Dua]) -> [Item] {
        entries.map { entry in
            Item(text: entry.text, isSunnah: entry.kind == .sunnah, isFavorite: entry.isFavorite)
        }
    }

    /// Writes the items for the widget and asks it to refresh.
    /// Does nothing if the App Group is not set up yet.
    static func save(_ items: [Item]) {
        guard let fileURL, let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
