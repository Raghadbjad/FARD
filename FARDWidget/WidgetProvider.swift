//
//  WidgetProvider.swift
//  FARDWidget
//

import WidgetKit
import Foundation

/// What the widget shows at one moment: a few random duas and sunnahs.
nonisolated struct WidgetEntry: TimelineEntry {
    let date: Date
    let duas: [WidgetItem]
    let sunnahs: [WidgetItem]
}

/// Tells iOS what to show and when. Every 2 hours the widget gets a new
/// random pick, and after 12 hours iOS asks for a fresh timeline.
// `nonisolated`: iOS calls these from a background thread, not the main one.
nonisolated struct WidgetProvider: TimelineProvider {
    /// Shown while the widget is loading, and in the widget gallery
    /// before anything is saved. Not real dua text, only empty space.
    func placeholder(in context: Context) -> WidgetEntry {
        WidgetEntry(date: .now, duas: [], sunnahs: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
        completion(makeEntry(at: .now, from: WidgetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
        let items = WidgetStore.load()
        let entries = (0..<6).map { step in
            let date = Calendar.current.date(byAdding: .hour, value: step * 2, to: .now) ?? .now
            return makeEntry(at: date, from: items)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    /// Picks up to 3 random duas and 2 random sunnahs.
    private func makeEntry(at date: Date, from items: [WidgetItem]) -> WidgetEntry {
        let duas = items.filter { !$0.isSunnah }.shuffled()
        let sunnahs = items.filter(\.isSunnah).shuffled()
        return WidgetEntry(date: date, duas: Array(duas.prefix(3)), sunnahs: Array(sunnahs.prefix(2)))
    }
}
