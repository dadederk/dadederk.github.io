import Foundation

struct BlogFeaturedContent {
    let heading: String?
    let mentions: [FeaturedMention]
    let quotes: [FeaturedQuoteItem]
}

struct BlogFeaturedContentLoader {
    private static let source = RequiredContent {
        try ContentFiles.decode(BlogFeaturedContentJSON.self, at: URL(fileURLWithPath: "ContentData/featured-posts.json"))
    }

    static func validate() throws { try source.validate() }

    private static let publicationsByTitle = loadPublicationsByTitle()
    private static let contentByPath = loadContentByPath()

    static func featuredContent(for path: String) -> BlogFeaturedContent? {
        contentByPath[path]
    }

    static func featuredPublicationContent(matching title: String) -> BlogFeaturedContent? {
        publicationsByTitle[title]
    }

    private static func loadContentByPath() -> [String: BlogFeaturedContent] {
        let decoded = source.value

        var contentByPath: [String: BlogFeaturedContent] = [:]
        for entry in decoded.posts {
            contentByPath[entry.path] = makeContent(
                heading: entry.heading,
                mentions: entry.mentions,
                quotes: entry.quotes
            )
        }
        return contentByPath
    }

    private static func loadPublicationsByTitle() -> [String: BlogFeaturedContent] {
        let decoded = source.value

        var contentByTitle: [String: BlogFeaturedContent] = [:]
        for entry in decoded.publications ?? [] {
            contentByTitle[entry.title] = makeContent(
                heading: entry.heading,
                mentions: entry.mentions,
                quotes: entry.quotes
            )
        }
        return contentByTitle
    }

    private static func makeContent(
        heading: String?,
        mentions: [FeaturedMentionJSON],
        quotes: [FeaturedQuoteJSON]
    ) -> BlogFeaturedContent {
        BlogFeaturedContent(
            heading: heading,
            mentions: mentions.map { mention in
                FeaturedMention(
                    title: mention.title,
                    target: mention.target
                )
            },
            quotes: quotes.map { quote in
                FeaturedQuoteItem(
                    text: quote.text,
                    sourceTitle: quote.sourceTitle,
                    sourceTarget: quote.sourceTarget
                )
            }
        )
    }
}

private struct BlogFeaturedContentJSON: Codable {
    let posts: [PostFeaturedContentJSON]
    let publications: [PublicationFeaturedContentJSON]?
}

private struct PublicationFeaturedContentJSON: Codable {
    let title: String
    let heading: String?
    let mentions: [FeaturedMentionJSON]
    let quotes: [FeaturedQuoteJSON]
}

private struct PostFeaturedContentJSON: Codable {
    let path: String
    let heading: String?
    let mentions: [FeaturedMentionJSON]
    let quotes: [FeaturedQuoteJSON]
}

private struct FeaturedMentionJSON: Codable {
    let title: String
    let target: String
}

private struct FeaturedQuoteJSON: Codable {
    let text: String
    let sourceTitle: String?
    let sourceTarget: String?
}
