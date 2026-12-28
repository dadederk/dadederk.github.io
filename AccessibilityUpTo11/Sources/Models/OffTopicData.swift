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
    private static let postsDirectory = "OffTopicContent/Posts"
    private static var cachedPosts: [OffTopicPost]?

    static let aboutSectionLimit = 3

    static func loadPosts() -> [OffTopicPost] {
        if let cached = cachedPosts {
            return cached
        }

        var posts: [OffTopicPost] = []
        do {
            let fileManager = FileManager.default
            let currentDirectory = URL(fileURLWithPath: fileManager.currentDirectoryPath)
            let postsURL = currentDirectory.appendingPathComponent(postsDirectory)
            let fileURLs = try fileManager.contentsOfDirectory(at: postsURL, includingPropertiesForKeys: nil)
                .filter { $0.pathExtension == "md" }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }

            for fileURL in fileURLs {
                if let post = parseMarkdownFile(at: fileURL) {
                    posts.append(post)
                }
            }
        } catch {
            print("Error loading Off Topic posts: \(error)")
        }

        posts.sort { $0.date > $1.date }
        cachedPosts = posts
        return posts
    }

    static func post(withSlug slug: String) -> OffTopicPost? {
        loadPosts().first { $0.slug == slug }
    }

    private static func parseMarkdownFile(at url: URL) -> OffTopicPost? {
        guard let content = try? String(contentsOf: url) else { return nil }

        let fileName = url.lastPathComponent
        let components = content.components(separatedBy: "---")
        guard components.count >= 3 else { return nil }

        let frontmatter = components[1].trimmingCharacters(in: .whitespacesAndNewlines)
        let markdownContent = components[2...].joined(separator: "---").trimmingCharacters(in: .whitespacesAndNewlines)

        var title = ""
        var author = ""
        var date = Date()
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
                date = parseDate(value) ?? date
            case "modified", "lastModified":
                modifiedDate = parseDate(value)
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

        // Only a leading illustration should double as the share image.
        let lead = MarkdownImage(line: String(markdownContent.prefix { !$0.isNewline }))
        let shareImage = image ?? lead?.path

        return OffTopicPost(
            title: title.isEmpty ? slugFrom(fileName: fileName) : title,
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

    private static func slugFrom(fileName: String) -> String {
        fileName.replacingOccurrences(of: ".md", with: "")
    }

    private static func parseDate(_ value: String) -> Date? {
        let iso8601Formatter = ISO8601DateFormatter()
        iso8601Formatter.formatOptions = [.withInternetDateTime]
        if let parsed = iso8601Formatter.date(from: value) {
            return parsed
        }

        let customFormatter = DateFormatter()
        customFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        customFormatter.locale = Locale(identifier: "en_US_POSIX")
        customFormatter.timeZone = TimeZone(identifier: "UTC")
        if let parsed = customFormatter.date(from: value) {
            return parsed
        }

        let dateOnlyFormatter = DateFormatter()
        dateOnlyFormatter.dateFormat = "yyyy-MM-dd"
        dateOnlyFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateOnlyFormatter.timeZone = TimeZone(identifier: "UTC")
        return dateOnlyFormatter.date(from: value)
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
