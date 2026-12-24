//
//  SharedContentReader.swift
//  FARDShared (used by the share extension; here so the unit tests can reach it)
//

import UIKit
import UniformTypeIdentifiers

/// What another app handed to us through the share sheet.
nonisolated enum SharedContent {
    case text(String)
    case image(UIImage)
    /// A link to an X post. X shares only the link, not the text.
    case xPost(URL)
    /// Some other web address, without any text.
    case linkOnly
    case nothing
}

/// Finds the dua inside whatever the other app shared.
nonisolated enum SharedContentReader {
    /// Arabic text comes first, then an X post, an image, then any other text.
    /// An image with an English caption is therefore read as an image.
    static func read(from items: [NSExtensionItem]) async -> SharedContent {
        let providers = items.flatMap { $0.attachments ?? [] }
        var hasLink = false
        var texts: [String] = []
        var xPost: URL?

        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier),
               let text = await loadText(from: provider) {
                xPost = xPost ?? XPostReader.postLink(in: text)
                if isOnlyLink(text) { hasLink = true } else { texts.append(text) }
            } else if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier),
                      !provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                hasLink = true
                if let link = await loadLink(from: provider) {
                    xPost = xPost ?? XPostReader.postLink(in: link.absoluteString)
                }
            }
        }

        if let arabic = texts.first(where: TextRecognitionService.containsArabicLetter) {
            return .text(arabic)
        }
        if let xPost { return .xPost(xPost) }
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier),
               let image = await SharedImageLoader.load(from: provider) {
                return .image(image)
            }
        }
        if let text = texts.first(where: { !isBlank($0) }) { return .text(text) }
        if hasLink { return .linkOnly }

        // Some apps put the text in the item itself, with no attachment.
        if let text = items.compactMap({ $0.attributedContentText?.string }).first(where: { !isBlank($0) }) {
            return isOnlyLink(text) ? .linkOnly : .text(text)
        }
        return .nothing
    }

    /// true when the text is one web address and nothing else.
    static func isOnlyLink(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return (trimmed.hasPrefix("https://") || trimmed.hasPrefix("http://"))
            && !trimmed.contains(where: \.isWhitespace)
    }

    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static func loadLink(from provider: NSItemProvider) async -> URL? {
        await withCheckedContinuation { continuation in
            _ = provider.loadObject(ofClass: URL.self) { link, _ in
                continuation.resume(returning: link)
            }
        }
    }

    private static func loadText(from provider: NSItemProvider) async -> String? {
        // The system answers with a callback; this turns it into `await`.
        await withCheckedContinuation { continuation in
            _ = provider.loadObject(ofClass: String.self) { text, _ in
                continuation.resume(returning: text)
            }
        }
    }
}
