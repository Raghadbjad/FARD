//
//  SharedContentReaderTests.swift
//  FARDTests
//

import Foundation
import Testing
import UIKit
@testable import FARD

/// Checks what we take from the things other apps share.
@MainActor
struct SharedContentReaderTests {
    private func item(_ objects: [NSItemProviderWriting]) -> NSExtensionItem {
        let item = NSExtensionItem()
        item.attachments = objects.map { NSItemProvider(object: $0) }
        return item
    }

    private func makeImage(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    @Test func textIsTakenAsItIs() async {
        let shared = "نص  تجريبي\nسطر ثانٍ"
        let content = await SharedContentReader.read(from: [item([shared as NSString])])
        guard case .text(let text) = content else { Issue.record("expected text"); return }
        #expect(text == shared)
    }

    @Test func linkAloneIsNotADua() async throws {
        let url = try #require(NSURL(string: "https://example.com/post/1"))
        guard case .linkOnly = await SharedContentReader.read(from: [item([url])]) else {
            Issue.record("expected linkOnly for a URL"); return
        }
        let asText = "https://example.com/post/1" as NSString
        guard case .linkOnly = await SharedContentReader.read(from: [item([asText])]) else {
            Issue.record("expected linkOnly for a URL sent as text"); return
        }
    }

    @Test func xLinkIsReadAsAPost() async throws {
        let url = try #require(NSURL(string: "https://x.com/user/status/123?s=46"))
        guard case .xPost(let link) = await SharedContentReader.read(from: [item([url])]) else {
            Issue.record("expected xPost"); return
        }
        #expect(link.absoluteString == "https://x.com/user/status/123")
    }

    @Test func arabicTextWinsOverALink() async throws {
        let url = try #require(NSURL(string: "https://example.com"))
        let content = await SharedContentReader.read(from: [item([url, "نص تجريبي" as NSString])])
        guard case .text(let text) = content else { Issue.record("expected text"); return }
        #expect(text == "نص تجريبي")
    }

    @Test func imageWinsOverAnEnglishCaption() async {
        let objects: [NSItemProviderWriting] = ["Photo" as NSString, makeImage(width: 40, height: 20)]
        guard case .image = await SharedContentReader.read(from: [item(objects)]) else {
            Issue.record("expected image"); return
        }
    }

    @Test func bigImagesAreMadeSmaller() throws {
        let data = try #require(makeImage(width: 4000, height: 1000).pngData())
        let small = try #require(SharedImageLoader.smallImage(from: data)?.cgImage)
        #expect(small.width == SharedImageLoader.maxPixels)
        #expect(small.height == SharedImageLoader.maxPixels / 4)
    }

    @Test func nothingShared() async {
        guard case .nothing = await SharedContentReader.read(from: []) else {
            Issue.record("expected nothing"); return
        }
    }
}
