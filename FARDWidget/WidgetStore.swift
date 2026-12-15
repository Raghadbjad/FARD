//
//  WidgetStore.swift
//  FARDWidget
//

import Foundation

/// One saved text, as the app writes it for the widget.
/// The app has the same struct (WidgetDataService.Item); the fields must match.
nonisolated struct WidgetItem: Codable, Hashable, Sendable {
    let text: String
    let isSunnah: Bool
    let isFavorite: Bool
}

/// Reads the file the app writes into the shared App Group folder.
nonisolated enum WidgetStore {
    /// Must match the App Group on both targets, and WidgetDataService in the app.
    static let appGroupID = "group.com.raghad.fard"

    static func load() -> [WidgetItem] {
        guard
            let folder = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID),
            let data = try? Data(contentsOf: folder.appendingPathComponent("widget-items.json")),
            let items = try? JSONDecoder().decode([WidgetItem].self, from: data)
        else { return [] }
        return items
    }
}
