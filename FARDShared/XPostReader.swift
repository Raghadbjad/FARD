//
//  XPostReader.swift
//  FARDShared (used by the share extension; here so the unit tests can reach it)
//

import Foundation

/// Gets the text of an X post from its link.
///
/// X shares only the link, so we ask X's public "oEmbed" service for the
/// text. It needs no account or key. This is the only network request in
/// FARD, and it happens only when the user shares an X post with it.
nonisolated enum XPostReader {
    /// The part of the answer we need: the post as a small piece of HTML.
    private struct Answer: Decodable {
        let html: String
    }

    /// Finds an X post link in the text. Only the user name and post number
    /// are kept, so the tracking codes X adds to links are not sent back.
    static func postLink(in text: String) -> URL? {
        let pattern = #"https?://(?:www\.|mobile\.)?(?:x|twitter)\.com/((?:i/web|\w+)/status/\d+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let path = Range(match.range(at: 1), in: text)
        else { return nil }
        return URL(string: "https://x.com/\(text[path])")
    }

    /// The post's text, or an empty text if it has only a photo or video.
    /// Throws when X does not answer, or the post is private or deleted.
    static func text(of link: URL) async throws -> String {
        var address = URLComponents()
        address.scheme = "https"
        address.host = "publish.x.com"
        address.path = "/oembed"
        address.queryItems = [
            URLQueryItem(name: "url", value: link.absoluteString),
            URLQueryItem(name: "omit_script", value: "true"),
            URLQueryItem(name: "hide_thread", value: "true"),
            // Asks X not to use this request for ads or suggestions.
            URLQueryItem(name: "dnt", value: "true")
        ]
        guard let url = address.url else { throw URLError(.badURL) }

        // An ephemeral session keeps no cookies and saves nothing.
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: URLRequest(url: url, timeoutInterval: 10))
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return postText(fromHTML: try JSONDecoder().decode(Answer.self, from: data).html)
    }

    /// Takes the post's words out of X's HTML. The words themselves are
    /// not changed; only the HTML around them and media links are removed.
    static func postText(fromHTML html: String) -> String {
        guard let start = html.range(of: "<p[^>]*>", options: .regularExpression),
              let end = html.range(of: "</p>", range: start.upperBound..<html.endIndex)
        else { return "" }

        var text = String(html[start.upperBound..<end.lowerBound])
        // t.co links point to photos and pages. Hashtags use other links, so they stay.
        text = text.replacingOccurrences(
            of: #"<a [^>]*href="https?://t\.co/[^>]*>[^<]*</a>"#, with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: #"<br\s*/?>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        // "&amp;" must be last, or "&amp;lt;" would be decoded twice.
        for (code, character) in [("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""),
                                  ("&#39;", "'"), ("&nbsp;", " "), ("&amp;", "&")] {
            text = text.replacingOccurrences(of: code, with: character)
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
