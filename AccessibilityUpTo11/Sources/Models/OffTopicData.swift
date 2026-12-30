import Foundation

/// Personal “Off Topic” posts kept outside Ignite’s main article pool.
struct OffTopicPost: Identifiable {
    var id: String { slug }

    let title: String
    let author: String
    let date: Date
    let modifiedDate: Date?
    let tags: [String]
    let image: String?
    let imageAlt: String?
    let content: String
    let excerpt: String
    let preview: String?
    let fileName: String

    var slug: String {
        fileName.replacingOccurrences(of: ".md", with: "")
    }

    var path: String {
        "/off-topic/\(slug)"
    }
}

enum OffTopicLoader {
    static let aboutSectionLimit = 3

    static let posts = RequiredContent {
        try ContentFiles.load("OffTopicContent/Posts", parse: parseMarkdownFile(at:))
            .sorted { $0.date > $1.date }
    }

    static func loadPosts() -> [OffTopicPost] { posts.value }

    static func post(withSlug slug: String) -> OffTopicPost? {
        loadPosts().first { $0.slug == slug }
    }

    static func parseMarkdownFile(at url: URL) throws -> OffTopicPost? {
        let content = try String(contentsOf: url, encoding: .utf8)
        let fileName = url.lastPathComponent
        let components = content.components(separatedBy: "---")
        guard components.count >= 3, components[0].isEmpty else { return nil }

        let frontmatter = components[1].trimmingCharacters(in: .whitespacesAndNewlines)
        let markdownContent = components[2...].joined(separator: "---").trimmingCharacters(in: .whitespacesAndNewlines)

        var title = ""
        var author = ""
        var date: Date?
        var modifiedDate: Date?
        var tags: [String] = []
        var image: String?
        var preview: String?
        var excerpt: String?

        for line in frontmatter.components(separatedBy: .newlines) {
            let parts = line.components(separatedBy: ": ")
            guard parts.count >= 2 else { continue }
            let key = parts[0].trimmingCharacters(in: .whitespaces)
            let value = parts[1...].joined(separator: ": ").trimmingCharacters(in: .whitespaces)

            switch key {
            case "title":
                title = value
            case "author":
                author = value
            case "date":
                date = ContentFiles.parseDate(value)
            case "modified", "lastModified":
                guard let parsed = ContentFiles.parseDate(value) else { return nil }
                modifiedDate = parsed
            case "tags":
                tags = parseArrayValue(value)
            case "preview" where !value.isEmpty:
                preview = value
            case "image":
                image = value
            case "excerpt" where !value.isEmpty:
                excerpt = value
            default:
                break
            }
        }

        guard let date, !title.isEmpty, !markdownContent.isEmpty else { return nil }

        // Only a leading illustration should double as the share image.
        let lead = MarkdownImage(line: String(markdownContent.prefix { !$0.isNewline }))
        let shareImage = image ?? lead?.path

        return OffTopicPost(
            title: title,
            author: author,
            date: date,
            modifiedDate: modifiedDate,
            tags: tags,
            image: shareImage,
            imageAlt: shareImage == lead?.path ? lead?.alt : nil,
            content: markdownContent,
            excerpt: excerpt ?? generateExcerpt(from: markdownContent),
            preview: preview,
            fileName: fileName
        )
    }


    private static func parseArrayValue(_ value: String) -> [String] {
        let trimmedValue = value.trimmingCharacters(in: .whitespaces)
        if trimmedValue.hasPrefix("[") && trimmedValue.hasSuffix("]") {
            let innerValue = String(trimmedValue.dropFirst().dropLast())
            return innerValue.components(separatedBy: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) }
                .filter { !$0.isEmpty }
        }
        return trimmedValue.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private static func generateExcerpt(from content: String) -> String {
        let cleaned = cleanMarkdownText(content)
        guard cleaned.count > 200 else { return cleaned }
        let truncated = String(cleaned.prefix(200))
        if let lastSpace = truncated.lastIndex(of: " ") {
            return String(truncated[..<lastSpace]) + "…"
        }
        return truncated + "…"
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
        cleanContent = cleanContent.replacingOccurrences(of: "**", with: "")
        cleanContent = cleanContent.replacingOccurrences(of: "__", with: "")
        return cleanContent.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
