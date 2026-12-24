//
//  SharedImageLoader.swift
//  FARDShared (used by the share extension; here so the unit tests can reach it)
//

import ImageIO
import UIKit
import UniformTypeIdentifiers

/// Loads a shared image in a smaller size.
///
/// iOS gives extensions much less memory than apps, and closes them if they
/// use too much. A full camera photo is far bigger than text reading needs.
nonisolated enum SharedImageLoader {
    /// The longest side in pixels. Still sharp enough for small harakat.
    static let maxPixels = 2400

    static func load(from provider: NSItemProvider) async -> UIImage? {
        if let data = await loadData(from: provider), let image = smallImage(from: data) {
            return image
        }
        // Screenshots shared right after taking them can arrive as a ready
        // image instead of file data, so try that way too.
        return await loadItem(from: provider)
    }

    /// Decodes the image directly at the small size, turned the right way up.
    static func smallImage(from data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }

    private static func loadData(from provider: NSItemProvider) async -> Data? {
        await withCheckedContinuation { continuation in
            _ = provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
                continuation.resume(returning: data)
            }
        }
    }

    private static func loadItem(from provider: NSItemProvider) async -> UIImage? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { item, _ in
                let image: UIImage?
                switch item {
                case let ready as UIImage: image = ready
                case let url as URL: image = (try? Data(contentsOf: url)).flatMap(smallImage)
                case let data as Data: image = smallImage(from: data)
                default: image = nil
                }
                continuation.resume(returning: image)
            }
        }
    }
}
