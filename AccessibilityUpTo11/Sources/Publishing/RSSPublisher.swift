import Foundation

enum RSSPublisher {
    static func publish(in buildDirectory: URL) throws {
        try write(
            name: "365-days-feed.rss",
            title: "#365DaysIOSAccessibility",
            path: "/365-days-ios-accessibility",
            description: "A year-long journey exploring iOS accessibility, one day at a time, with practical tips and implementation ideas.",
            items: Days365Loader.loadPosts().map {
                Item(title: $0.seriesTitle, path: $0.path, date: $0.date, excerpt: $0.excerpt, tags: $0.tags, image: $0.image)
            },
            in: buildDirectory
        )
        try write(
            name: "off-topic-feed.rss",
            title: "Off Topic",
            path: "/off-topic",
            description: "Personal views on iOS development, AI, and the technology industry from Accessibility up to 11!",
            items: OffTopicLoader.loadPosts().map {
                Item(title: $0.title, path: $0.path, date: $0.date, excerpt: $0.excerpt, tags: $0.tags, image: $0.image)
            },
            in: buildDirectory
        )
        try validateFeeds(in: buildDirectory)
    }

    /// Ignite owns the main feed. Verify it alongside both site-generated feeds.
    static func validateFeeds(in buildDirectory: URL) throws {
        for name in ["feed.rss", "365-days-feed.rss", "off-topic-feed.rss"] {
            try FeedValidator(directory: buildDirectory).validate(name)
        }
    }

    private struct Item {
        let title: String
        let path: String
        let date: Date
        let excerpt: String
        let tags: [String]
        let image: String?
    }

    private static func write(name: String, title: String, path: String, description: String,
                              items: [Item], in directory: URL) throws {
        let link = SiteMeta.absolutePageURL(for: path)
        let selfLink = SiteMeta.absoluteAssetURL(for: name)
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"

        let buildDate = dateFormatter.string(from: Date())
        let lastBuildDate = items.first?.date ?? Date()
        let lastBuildDateString = dateFormatter.string(from: lastBuildDate)

        var rss = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
        <channel>
        <title>\(XMLText.escape(title))</title>
        <link>\(link)</link>
        <description>\(XMLText.escape(description))</description>
        <language>en-us</language>
        <copyright>Copyright © Daniel Devesa Derksen-Staats. Licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)</copyright>
        <managingEditor>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</managingEditor>
        <webMaster>hello@accessibilityUpTo11.com (Dani Devesa Derksen-Staats)</webMaster>
        <pubDate>\(buildDate)</pubDate>
        <lastBuildDate>\(lastBuildDateString)</lastBuildDate>
        <generator>Ignite Static Site Generator</generator>
        <image>
        <url>https://accessibilityupto11.com/Images/Site/Global/LogoShare.png</url>
        <title>\(XMLText.escape(title))</title>
        <link>\(link)</link>
        <width>144</width>
        <height>144</height>
        </image>
        <atom:link href="\(selfLink)" rel="self" type="application/rss+xml" />

        """

        for post in items {
            let pubDate = dateFormatter.string(from: post.date)
            let guid = SiteMeta.absolutePageURL(for: post.path)
            let cleanTitle = XMLText.escape(post.title)
            let cleanExcerpt = XMLText.escape(post.excerpt)
            let categories = post.tags.map { "<category>\(XMLText.escape($0))</category>" }.joined(separator: "\n")
            let enclosure = try post.image.map { try FeedEnclosure(path: $0, in: directory).xml } ?? ""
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

        try rss.write(to: directory.appendingPathComponent(name), atomically: true, encoding: .utf8)
        BuildLogger.success(.rss, "generated \(name) with \(items.count) posts")
    }
}
