//
//  SharedInboxImporter.swift
//  FARD
//

import Foundation
import SwiftData

/// Moves texts saved from other apps into the library.
enum SharedInboxImporter {
    /// Saves every waiting item, then deletes its file.
    /// If saving fails, the files stay, so nothing the user saved is lost.
    static func importAll(into context: ModelContext, from folder: URL? = SharedInbox.folder) {
        let items = SharedInbox.items(in: folder)
        guard !items.isEmpty else { return }

        var added: [Dua] = []
        for item in items where !isAlreadySaved(item, in: context) {
            let dua = Dua(text: item.text, kind: item.isSunnah ? .sunnah : .dua, createdAt: item.createdAt)
            context.insert(dua)
            added.append(dua)
        }

        do {
            try context.save()
            items.forEach { SharedInbox.remove($0, from: folder) }
        } catch {
            added.forEach(context.delete)
        }
    }

    /// true if the app saved this item before but closed before deleting its file.
    private static func isAlreadySaved(_ item: SharedItem, in context: ModelContext) -> Bool {
        let date = item.createdAt
        let sameMoment = FetchDescriptor<Dua>(predicate: #Predicate { $0.createdAt == date })
        let matches = (try? context.fetch(sameMoment)) ?? []
        return matches.contains { $0.text == item.text }
    }
}
