//
//  XPostReaderTests.swift
//  FARDTests
//

import Foundation
import Testing
@testable import FARD

/// Checks the X link and the text we take from X's answer. No network is used.
struct XPostReaderTests {

    @Test(arguments: [
        "https://x.com/user_1/status/123?s=46&t=abc",
        "https://twitter.com/user_1/status/123",
        "Look at this: https://mobile.twitter.com/user_1/status/123/photo/1"
    ])
    func linkIsFoundWithoutTracking(text: String) {
        #expect(XPostReader.postLink(in: text)?.absoluteString == "https://x.com/user_1/status/123")
    }

    @Test(arguments: ["https://x.com/user_1", "https://example.com/a/status/123", "https://notx.com/a/status/1"])
    func otherLinksAreNotPosts(text: String) {
        #expect(XPostReader.postLink(in: text) == nil)
    }

    @Test func wordsAndLinesAreKept() {
        let html = """
        <blockquote class="twitter-tweet"><p lang="ar" dir="rtl">نَصٌّ  تجريبي &amp; ثانٍ<br>سطر \
        <a href="https://twitter.com/hashtag/tag?src=hash">#وسم</a> \
        <a href="https://t.co/abc">pic.twitter.com/abc</a></p>&mdash; Name (@user) \
        <a href="https://twitter.com/user/status/1">May 5, 2014</a></blockquote>
        """
        #expect(XPostReader.postText(fromHTML: html) == "نَصٌّ  تجريبي & ثانٍ\nسطر #وسم")
    }

    @Test func postWithOnlyAPhotoHasNoText() {
        let html = #"<blockquote><p lang="zxx" dir="ltr"><a href="https://t.co/abc">pic.twitter.com/abc</a></p></blockquote>"#
        #expect(XPostReader.postText(fromHTML: html).isEmpty)
    }
}
