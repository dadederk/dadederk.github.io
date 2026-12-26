import Foundation
#if canImport(FoundationXML)
import FoundationXML
#endif

enum RSSPublisher {
    static func publish(in buildDirectory: URL) throws {
        try generate365DaysRSSFeed(in: buildDirectory)
        try generateOffTopicRSSFeed(in: buildDirectory)
        try validateFeeds(in: buildDirectory)
    }

    /// Ignite owns the main feed. Verify it alongside both site-generated feeds.
    static func validateFeeds(in buildDirectory: URL) throws {
        for name in ["feed.rss", "365-days-feed.rss", "off-topic-feed.rss"] {
            let data = try Data(contentsOf: buildDirectory.appendingPathComponent(name))
            let parser = XMLParser(data: data)
            guard parser.parse(), parser.parserError == nil else {
                throw NSError(domain: "RSSPublisher", code: 1, userInfo: [
                    NSLocalizedDescriptionKey: "Invalid XML in \(name) at line \(parser.lineNumber)"
                ])
            }
        }
    }

    /// Generate RSS feed for 365 Days iOS Accessibility content
    private static func generate365DaysRSSFeed(in buildDirectory: URL) throws {
        BuildLogger.step(.rss, "loading 365 Days iOS Accessibility posts")

        let posts = Days365Loader.loadPosts()
        BuildLogger.detail("Loaded \(posts.count) posts; publishing all entries")

        BuildLogger.step(.rss, "generating 365 Days iOS Accessibility feed")
        let rssContent = generateRSSFeedContent(for: posts)

        let rssFile = buildDirectory.appendingPathComponent("365-days-feed.rss")

        try rssContent.write(to: rssFile, atomically: true, encoding: .utf8)
        BuildLogger.success(.rss, "generated 365 Days feed with \(posts.count) posts")
    }

    /// Generate RSS feed for Off Topic personal posts
    private static func generateOffTopicRSSFeed(in buildDirectory: URL) throws {
        BuildLogger.step(.rss, "loading Off Topic posts")

        let posts = OffTopicLoader.loadPosts()
        BuildLogger.detail("Loaded \(posts.count) Off Topic posts")

        BuildLogger.step(.rss, "generating Off Topic feed")
        let rssContent = generateOffTopicRSSFeedContent(for: posts)

        let rssFile = buildDirectory.appendingPathComponent("off-topic-feed.rss")

        try rssContent.write(to: rssFile, atomically: true, encoding: .utf8)
        BuildLogger.success(.rss, "generated Off Topic feed with \(posts.count) posts")
    }

    private static func generateOffTopicRSSFeedContent(for posts: [OffTopicPost]) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        let buildDate = dateFormatter.string(from: Date())
        let lastBuildDate = posts.first?.date ?? Date()
        let lastBuildDateString = dateFormatter.string(from: lastBuildDate)

        var rss = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
        <channel>
        <title>Off Topic</title>
        <link>https://accessibilityupto11.com/off-topic/</link>
        <description>Personal views on iOS development, AI, and the technology industry from Accessibility up to 11!</description>
        <language>en-us</language>
        <copyright>Copyright © Daniel Devesa Derksen-Staats. Licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)</copyright>
        <managingEditor>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</managingEditor>
        <webMaster>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</webMaster>
        <pubDate>\(buildDate)</pubDate>
        <lastBuildDate>\(lastBuildDateString)</lastBuildDate>
        <generator>Ignite Static Site Generator</generator>
        <image>
        <url>https://accessibilityupto11.com/Images/Site/Global/LogoShare.png</url>
        <title>Off Topic</title>
        <link>https://accessibilityupto11.com/off-topic/</link>
        <width>144</width>
        <height>144</height>
        </image>
        <atom:link href="https://accessibilityupto11.com/off-topic-feed.rss" rel="self" type="application/rss+xml" />

        """

        for post in posts {
            let pubDate = dateFormatter.string(from: post.date)
            let guid = SiteMeta.absolutePageURL(for: post.path)
            let cleanTitle = XMLText.escape(post.title)
            let cleanExcerpt = XMLText.escape(post.excerpt)
            let categories = post.tags.map { "<category>\(XMLText.escape($0))</category>" }.joined(separator: "\n")
            let enclosure: String
            if let imagePath = post.image {
                let absoluteImage = "https://accessibilityupto11.com\(imagePath)"
                enclosure = "<enclosure url=\"\(absoluteImage)\" type=\"image/png\" />"
            } else {
                enclosure = ""
            }

            rss += """
            <item>
            <title>\(cleanTitle)</title>
            <link>\(guid)</link>
            <description>\(cleanExcerpt)</description>
            <author>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</author>
            <pubDate>\(pubDate)</pubDate>
            <guid isPermaLink="true">\(guid)</guid>
            \(categories)
            \(enclosure)
            </item>

            """
        }

        rss += """
        </channel>
        </rss>
        """

        return rss
    }

    /// Generate RSS XML content for 365 days posts
    private static func generateRSSFeedContent(for posts: [Days365Data]) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        let buildDate = dateFormatter.string(from: Date())
        let lastBuildDate = posts.first?.date ?? Date()
        let lastBuildDateString = dateFormatter.string(from: lastBuildDate)

        var rss = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
        <channel>
        <title>#365DaysIOSAccessibility</title>
        <link>https://accessibilityupto11.com/365-days-ios-accessibility/</link>
        <description>A year-long journey exploring iOS accessibility, one day at a time. Each post shares practical insights, tips, and techniques to make your iOS apps more accessible.</description>
        <language>en-us</language>
        <copyright>Copyright © Daniel Devesa Derksen-Staats. Licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)</copyright>
        <managingEditor>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</managingEditor>
        <webMaster>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</webMaster>
        <pubDate>\(buildDate)</pubDate>
        <lastBuildDate>\(lastBuildDateString)</lastBuildDate>
        <generator>Ignite Static Site Generator</generator>
        <image>
        <url>https://accessibilityupto11.com/Images/Site/Global/LogoShare.png</url>
        <title>#365DaysIOSAccessibility</title>
        <link>https://accessibilityupto11.com/365-days-ios-accessibility/</link>
        <width>144</width>
        <height>144</height>
        </image>
        <atom:link href="https://accessibilityupto11.com/365-days-feed.rss" rel="self" type="application/rss+xml" />

        """

        for post in posts {
            let pubDate = dateFormatter.string(from: post.date)
            let guid = SiteMeta.absolutePageURL(for: post.path)

            let cleanTitle = XMLText.escape(post.seoTitle)
            let cleanExcerpt = XMLText.escape(post.excerpt)
            let categories = post.tags.map { "<category>\(XMLText.escape($0))</category>" }.joined(separator: "\n")
            let enclosure: String
            if let imagePath = post.image {
                let absoluteImage = "https://accessibilityupto11.com\(imagePath)"
                enclosure = "<enclosure url=\"\(absoluteImage)\" type=\"image/png\" />"
            } else {
                enclosure = ""
            }

            rss += """
            <item>
            <title>\(cleanTitle)</title>
            <link>\(guid)</link>
            <description>\(cleanExcerpt)</description>
            <author>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</author>
            <pubDate>\(pubDate)</pubDate>
            <guid isPermaLink="true">\(guid)</guid>
            \(categories)
            \(enclosure)
            </item>

            """
        }

        rss += """
        </channel>
        </rss>
        """

        return rss
    }
}
