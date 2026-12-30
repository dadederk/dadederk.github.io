import Foundation
import Ignite

/// Data model for 365 Days iOS Accessibility content
struct Days365Data: Identifiable {
    var id: String { fileName }
    let title: String
    /// Search and sharing title. The on-page heading keeps the curated topic.
    let seoTitle: String
    let author: String
    let date: Date
    let modifiedDate: Date?
    let tags: [String]
    let categories: [String]
    let series: [String]
    let image: String?
    let content: String
    let excerpt: String
    let preview: String?
    let fileName: String
    let dayNumber: Int
    
    /// URL path for this 365 days post
    var path: String {
        "/365-days-ios-accessibility/\(fileName.replacingOccurrences(of: ".md", with: ""))"
    }
    
    @MainActor func tagLinks() -> [Link] {
        tags.filter(Days365Loader.isNavigationTag).map { tag in
            Link(target: Days365Loader.tagPath(for: tag)) {
                Badge(tag).role(.primary)
            }
            .relationship(.tag)
        }
    }

    /// Keep the series number in feeds and discovery, even with an editorial search title.
    var seriesTitle: String { "\(title): \(topicTitle)" }

    /// Curated topic for the on-page H1 (without the `Day N` prefix).
    var topicTitle: String {
        RecommendedTitlesLoader.title(for: dayNumber)
            ?? seoTitleTopicFallback
    }

    private var seoTitleTopicFallback: String {
        let prefix = "\(title): "
        if seoTitle.hasPrefix(prefix) {
            return String(seoTitle.dropFirst(prefix.count))
        }
        return seoTitle == title ? title : seoTitle
    }
}

/// Loader for 365 Days iOS Accessibility markdown content
struct Days365Loader {
    static let posts = RequiredContent {
        try ContentFiles.load("Days365Content/Posts", parse: parseMarkdownFile(at:))
            .sorted { $0.dayNumber > $1.dayNumber }
    }

    static func loadPosts() -> [Days365Data] { posts.value }

    /// Parse a single markdown file into Days365Data
    static func parseMarkdownFile(at url: URL) throws -> Days365Data? {
        let content = try String(contentsOf: url, encoding: .utf8)
        let fileName = url.lastPathComponent
        guard let match = fileName.wholeMatch(of: #/day-([0-9]{3})\.md/#),
              let dayNumber = Int(match.1) else { return nil }
        let components = content.components(separatedBy: "---")
        guard components.count >= 3, components[0].isEmpty else { return nil }
        
        let frontmatter = components[1].trimmingCharacters(in: .whitespacesAndNewlines)
        let markdownContent = components[2...].joined(separator: "---").trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Parse frontmatter
        var title = ""
        var seoTitleOverride: String?
        var author = ""
        var date: Date?
        var modifiedDate: Date?
        var tags: [String] = []
        var categories: [String] = []
        var series: [String] = []
        var image: String?
        var preview: String?
        
        let lines = frontmatter.components(separatedBy: .newlines)
        for line in lines {
            let components = line.components(separatedBy: ": ")
            guard components.count >= 2 else { continue }
            
            let key = components[0].trimmingCharacters(in: .whitespaces)
            let value = components[1...].joined(separator: ": ").trimmingCharacters(in: .whitespaces)
            
            switch key {
            case "title":
                title = value
            case "seoTitle":
                seoTitleOverride = value
            case "author":
                author = value
            case "date":
                date = ContentFiles.parseDate(value)
            case "modified", "lastModified":
                guard let parsed = ContentFiles.parseDate(value) else { return nil }
                modifiedDate = parsed
            case "tags":
                tags = Self.parseArrayValue(value)
            case "categories":
                categories = Self.parseArrayValue(value)
            case "series":
                series = Self.parseArrayValue(value)
            case "preview" where !value.isEmpty:
                preview = value
            case "image":
                image = value
            default:
                break
            }
        }
        
        guard let date, title == "Day \(dayNumber)", !markdownContent.isEmpty else { return nil }

        // Keep worked examples and fenced code out of feed summaries.
        let excerpt = preview == nil
            ? Self.cleanMarkdownText(markdownContent)
            : Self.generateExcerpt(from: markdownContent)
        let seoTitle = Self.generateSEOTitle(
            dayNumber: dayNumber,
            displayTitle: title,
            override: seoTitleOverride,
            content: markdownContent
        )
        
        if seoTitleOverride == nil, RecommendedTitlesLoader.title(for: dayNumber) == nil {
            print("Warning: No curated title for day \(dayNumber) (\(fileName)); regenerate RecommendedTitles.generated.swift")
        }

        return Days365Data(
            title: title,
            seoTitle: seoTitle,
            author: author,
            date: date,
            modifiedDate: modifiedDate,
            tags: tags,
            categories: categories,
            series: series,
            image: image,
            content: markdownContent,
            excerpt: excerpt,
            preview: preview,
            fileName: fileName,
            dayNumber: dayNumber
        )
    }


    /// Parse array values from YAML (handles both comma-separated and bracket format)
    private static func parseArrayValue(_ value: String) -> [String] {
        let trimmedValue = value.trimmingCharacters(in: .whitespaces)
        
        // Handle bracket format: ["item1", "item2"]
        if trimmedValue.hasPrefix("[") && trimmedValue.hasSuffix("]") {
            let innerValue = String(trimmedValue.dropFirst().dropLast())
            return innerValue.components(separatedBy: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) }
                .filter { !$0.isEmpty }
        }
        
        // Handle comma-separated format: item1, item2, item3
        return trimmedValue.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
    
    /// Generate excerpt from markdown content
    private static func generateExcerpt(from content: String) -> String {
        let introduction = content.components(separatedBy: "\n## ").first ?? content
        let prose = introduction.components(separatedBy: "\n```").first ?? introduction
        let summary = cleanMarkdownText(prose)
        return summary.isEmpty ? cleanMarkdownText(content) : summary
    }

    /// SEO/social title: optional frontmatter override, else curated title from
    /// `recommended-titles.md`, else `Day N: first sentence`.
    private static func generateSEOTitle(
        dayNumber: Int,
        displayTitle: String,
        override: String?,
        content: String
    ) -> String {
        if let override, !override.isEmpty {
            return override
        }

        let dayLabel = displayTitle.isEmpty ? "Day \(dayNumber)" : displayTitle
        if let recommendedTitle = RecommendedTitlesLoader.title(for: dayNumber) {
            return "\(dayLabel): \(recommendedTitle)"
        }

        guard let firstSentence = firstSentence(from: content), !firstSentence.isEmpty else {
            return dayLabel
        }

        let maxTopicLength = 70
        let topic = truncateAtWordBoundary(firstSentence, limit: maxTopicLength)
        return "\(dayLabel): \(topic)"
    }

    /// First sentence from markdown body, with images/links stripped.
    private static func firstSentence(from content: String) -> String? {
        let cleaned = cleanMarkdownText(content)
        guard !cleaned.isEmpty else { return nil }

        let paragraph = cleaned
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { !$0.isEmpty && !$0.hasPrefix("#") && !$0.hasPrefix("```") }
            ?? cleaned

        let sentenceEnders = CharacterSet(charactersIn: ".!?")
        if let range = paragraph.rangeOfCharacter(from: sentenceEnders) {
            let sentence = String(paragraph[..<range.upperBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            return sentence.isEmpty ? paragraph : sentence
        }

        return paragraph
    }

    private static func cleanMarkdownText(_ content: String) -> String {
        var cleanContent = content

        cleanContent = cleanContent.replacingOccurrences(
            of: "!\\[([^\\]]*)\\]\\([^\\)]*\\)",
            with: "",
            options: .regularExpression
        )

        cleanContent = cleanContent.replacingOccurrences(
            of: "\\[([^\\]]*)\\]\\([^\\)]*\\)",
            with: "$1",
            options: .regularExpression
        )

        cleanContent = cleanContent.replacingOccurrences(
            of: "#\\S+",
            with: "",
            options: .regularExpression
        )

        return cleanContent.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func truncateAtWordBoundary(_ text: String, limit: Int) -> String {
        guard text.count > limit else { return text }

        let truncated = String(text.prefix(limit))
        if let lastSpace = truncated.lastIndex(of: " ") {
            return String(truncated[..<lastSpace]).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
        }

        return truncated.trimmingCharacters(in: .whitespacesAndNewlines) + "…"
    }
    
    static func tagPath(for tag: String) -> String {
        "/365-days-ios-accessibility/tag/\(tagSlug(for: tag))"
    }

    static func posts(withTag tag: String) -> [Days365Data] {
        let slug = tagSlug(for: tag)
        let key = legacyTagNames[slug].map { tagSlug(for: $0) } ?? slug
        return index.postsBySlug[key] ?? []
    }

    /// Normalized slug for a tag name (used for URLs and deduplication).
    static func tagSlug(for tag: String) -> String {
        tag
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "#", with: "")
    }

    /// Resolve old names for lookups and bookmarks without duplicate badges.
    static let legacyTagNames = [
        "accessibility-identifier": "accessibilityIdentifier",
        "speechpitch": "accessibilitySpeechPitch",
        "accessibilitycontainer": "accessibilityContainerType",
        "haptic": "Haptics",
        "human-interface-guidelines": "HIG",
        "switch": "Switch Control"
    ]

    static func isNavigationTag(_ tag: String) -> Bool {
        legacyTagNames[tagSlug(for: tag)] == nil
    }

    static func allTags() -> [String] { index.labels }

    // Extract hashtags once. A post may mention a front-matter tag again in its body.
    private static let index = TagIndex(posts: loadPosts())

    private struct TagIndex {
        var postsBySlug: [String: [Days365Data]] = [:]
        var slugsByPost: [String: Set<String>] = [:]
        let labels: [String]

        init(posts: [Days365Data]) {
            var counts: [String: [String: Int]] = [:]
            for post in posts {
                var slugs = Set<String>()
                for tag in post.tags + extractHashtags(from: post.content) {
                    let slug = tagSlug(for: tag)
                    guard !slug.isEmpty else { continue }
                    counts[slug, default: [:]][tag, default: 0] += 1
                    if slugs.insert(slug).inserted {
                        postsBySlug[slug, default: []].append(post)
                    }
                }
                slugsByPost[post.id] = slugs
            }
            labels = counts.values.compactMap { spellings in
                spellings.sorted {
                    $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value
                }.first?.key
            }.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        }
    }

    static func extractHashtags(from content: String) -> [String] {
        content.matches(of: #/#([a-zA-Z0-9_-]+)/#).map { String($0.1) }
    }

    /// Find post by filename (without extension)
    static func post(withFileName fileName: String) -> Days365Data? {
        return loadPosts().first { post in
            post.fileName.replacingOccurrences(of: ".md", with: "") == fileName
        }
    }
    
    /// Get related posts for a given post
    /// Returns up to `limit` posts: fill from specific tags first, then general tags, then any posts.
    static func relatedPosts(for post: Days365Data, limit: Int = 3) -> [Days365Data] {
        let allPosts = loadPosts()
        let currentPostId = post.id
        
        // Define general tags (fallback)
        let generalTagNames = ["accessibility", "a11y", "ios"]
        let generalTags = Set(generalTagNames.map { $0.lowercased() })
        
        let currentPostTags = index.slugsByPost[post.id] ?? []
        // Separate specific tags from general tags
        let specificTags = currentPostTags.filter { !generalTags.contains($0) }
        
        var relatedPosts: [Days365Data] = []
        var usedPostIds = Set([currentPostId])
        
        func appendFromCandidates(_ candidates: [Days365Data]) {
            for candidate in Self.prioritizeRelatedCandidates(candidates) {
                if relatedPosts.count >= limit { break }
                guard !usedPostIds.contains(candidate.id) else { continue }
                relatedPosts.append(candidate)
                usedPostIds.insert(candidate.id)
            }
        }
        
        // First, fill as many slots as possible from posts sharing specific tags
        if !specificTags.isEmpty {
            let specificMatches = allPosts.filter { candidate in
                candidate.id != post.id && !specificTags.isDisjoint(with: index.slugsByPost[candidate.id] ?? [])
            }

            let byScore = Dictionary(grouping: specificMatches) { candidate in
                specificTags.intersection(index.slugsByPost[candidate.id] ?? []).count
            }

            for score in byScore.keys.sorted(by: >) {
                if relatedPosts.count >= limit { break }
                appendFromCandidates(byScore[score] ?? [])
            }
        }
        
        // If we still need more posts, fill from general tags the current post actually has
        if relatedPosts.count < limit {
            let applicableGeneralTags = generalTagNames.filter { name in
                currentPostTags.contains(name.lowercased())
            }
            
            for tag in applicableGeneralTags {
                if relatedPosts.count >= limit { break }
                let postsWithTag = posts(withTag: tag)
                    .filter { !usedPostIds.contains($0.id) }
                appendFromCandidates(postsWithTag)
            }
        }
        
        // If we still don't have enough, fill with any remaining posts
        if relatedPosts.count < limit {
            let remainingPosts = allPosts.filter { !usedPostIds.contains($0.id) }
            appendFromCandidates(remainingPosts)
        }
        
        return relatedPosts
    }
    
    /// Prefer posts with images, with light shuffling within each group.
    private static func prioritizeRelatedCandidates(_ posts: [Days365Data]) -> [Days365Data] {
        let withImages = posts.filter { $0.image != nil }.shuffled()
        let withoutImages = posts.filter { $0.image == nil }.shuffled()
        return withImages + withoutImages
    }
}


