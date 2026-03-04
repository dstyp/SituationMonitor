// RSSParser.swift
// SituationMonitor — RSS 2.0 and Atom feed parser
//
// Parses both RSS 2.0 (<item>) and Atom (<entry>) formats.
// Handles CDATA, HTML-encoded descriptions, and multiple date formats.

import Foundation

enum RSSParser {
    static func parse(data: Data, feed: NewsFeed) -> [NewsItem] {
        let parser = _XMLFeedParser(feed: feed)
        return parser.parse(data: data)
    }
}

// MARK: - Internal XML Parser

private final class _XMLFeedParser: NSObject, XMLParserDelegate {

    let feed: NewsFeed

    private var items:              [NewsItem] = []
    private var buffer:             String     = ""
    private var currentTitle:       String     = ""
    private var currentLink:        String     = ""
    private var currentDescription: String     = ""
    private var currentPubDate:     String     = ""
    private var currentGUID:        String     = ""
    private var inItem:             Bool       = false
    private var isAtom:             Bool       = false

    init(feed: NewsFeed) { self.feed = feed }

    func parse(data: Data) -> [NewsItem] {
        items = []
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        return items
    }

    // MARK: XMLParserDelegate

    func parser(
        _ parser: XMLParser,
        didStartElement element: String,
        namespaceURI: String?,
        qualifiedName: String?,
        attributes attr: [String: String] = [:]
    ) {
        buffer = ""
        let el = element.lowercased()

        if el == "feed" { isAtom = true }

        if el == "item" || el == "entry" {
            inItem = true
            currentTitle = ""
            currentLink  = ""
            currentDescription = ""
            currentPubDate = ""
            currentGUID = ""
        }

        // Atom <link href="...">
        if el == "link", inItem, let href = attr["href"], !href.isEmpty {
            currentLink = href
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        buffer += string
    }

    func parser(_ parser: XMLParser, foundCDATA cdataBlock: Data) {
        if let s = String(data: cdataBlock, encoding: .utf8) { buffer += s }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement element: String,
        namespaceURI: String?,
        qualifiedName: String?
    ) {
        let text = buffer.trimmingCharacters(in: .whitespacesAndNewlines)
        let el   = element.lowercased()

        if inItem {
            switch el {
            case "title":
                currentTitle = text.strippedHTML
            case "link":
                if currentLink.isEmpty { currentLink = text }
            case "description", "summary", "content", "content:encoded":
                if currentDescription.isEmpty { currentDescription = text.strippedHTML }
            case "pubdate", "published", "updated", "dc:date":
                currentPubDate = text
            case "guid", "id":
                currentGUID = text
            default: break
            }
        }

        if el == "item" || el == "entry" {
            inItem = false
            guard !currentTitle.isEmpty, !currentLink.isEmpty else { return }

            let date = parseDate(currentPubDate)
            let id   = currentGUID.isEmpty ? currentLink : currentGUID

            items.append(NewsItem(
                id:          id,
                title:       currentTitle,
                description: currentDescription,
                url:         currentLink,
                source:      feed.name,
                publishedAt: date ?? Date(),
                category:    feed.category
            ))
        }

        buffer = ""
    }

    // MARK: - Date Parsing

    private static let rfc822Formats = [
        "EEE, dd MMM yyyy HH:mm:ss zzz",
        "EEE, dd MMM yyyy HH:mm:ss Z",
        "dd MMM yyyy HH:mm:ss zzz",
    ]

    private func parseDate(_ string: String) -> Date? {
        guard !string.isEmpty else { return nil }

        // ISO 8601
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = iso.date(from: string) { return d }
        iso.formatOptions = [.withInternetDateTime]
        if let d = iso.date(from: string) { return d }

        // RFC 822 / 2822
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        for format in Self.rfc822Formats {
            fmt.dateFormat = format
            if let d = fmt.date(from: string) { return d }
        }
        return nil
    }
}

// MARK: - String HTML Stripping

private extension String {
    /// Strip HTML tags and decode common entities.
    var strippedHTML: String {
        // Remove tags
        var result = replacingOccurrences(
            of: "<[^>]+>", with: " ", options: .regularExpression
        )
        // Decode entities
        let entities: [(String, String)] = [
            ("&amp;",  "&"), ("&lt;",   "<"), ("&gt;",   ">"),
            ("&quot;", "\""), ("&#39;",  "'"), ("&nbsp;", " "),
            ("&apos;", "'"), ("&#8211;", "–"), ("&#8212;", "—"),
        ]
        for (encoded, decoded) in entities {
            result = result.replacingOccurrences(of: encoded, with: decoded)
        }
        // Collapse whitespace
        return result
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
