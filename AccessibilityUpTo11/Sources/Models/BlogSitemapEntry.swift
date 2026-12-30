import Foundation

/// Lightweight frontmatter reader used by post-publish sitemap generation.
/// Ignite's `Article` environment is unavailable outside page rendering.
struct BlogSitemapEntry {
    let sourceURL: URL
    let excerpt: String
    var slug: String { sourceURL.deletingPathExtension().lastPathComponent }
    var path: String { "/post/\(slug)" }
    let title: String
    let date: Date
    let modifiedDate: Date?
    let tags: [String]
    let image: String?

    var lastModifiedDate: Date { modifiedDate ?? date }

    static let posts = RequiredContent {
        try ContentFiles.load("Content/post", parse: parse(at:))
            .sorted { $0.date > $1.date }
    }

    static func loadAll() -> [BlogSitemapEntry] { posts.value }

    /// Blog tag pages Ignite writes under `Build/tags`.
    static func blogTagPaths(in buildDirectory: URL) -> [String] {
        let fileManager = FileManager.default
        let tagsDirectory = buildDirectory.appendingPathComponent("tags")

        guard let contents = try? fileManager.contentsOfDirectory(
            at: tagsDirectory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return ["/tags"]
        }

        var paths = ["/tags"]
        for item in contents {
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: item.path, isDirectory: &isDirectory),
                  isDirectory.boolValue
            else {
                continue
            }
            paths.append("/tags/\(item.lastPathComponent)")
        }
        return paths.sorted()
    }

    static func parse(at url: URL) throws -> BlogSitemapEntry? {
        let content = try String(contentsOf: url, encoding: .utf8)
        let components = content.components(separatedBy: "---")
        guard components.count >= 3, components[0].isEmpty else { return nil }

        let frontmatter = components[1].trimmingCharacters(in: .whitespacesAndNewlines)
        var title = ""
        var date: Date?
        var modifiedDate: Date?
        var tags: [String] = []
        var image: String?

        for line in frontmatter.components(separatedBy: .newlines) {
            let parts = line.components(separatedBy: ": ")
            guard parts.count >= 2 else { continue }
            let key = parts[0].trimmingCharacters(in: .whitespaces)
            let value = parts[1...].joined(separator: ": ").trimmingCharacters(in: .whitespaces)

            switch key {
            case "title":
                title = value
            case "date":
                date = ContentFiles.parseDate(value)
            case "modified", "lastModified":
                guard let parsed = ContentFiles.parseDate(value) else { return nil }
                modifiedDate = parsed
            case "tags":
                tags = value
                    .trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
                    .split(separator: ",")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) }
                    .filter { !$0.isEmpty }
            case "image":
                image = value
            default:
                break
            }
        }

        let body = components.dropFirst(2).joined(separator: "---").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let date, !title.isEmpty, !body.isEmpty else { return nil }
        return BlogSitemapEntry(
            sourceURL: url,
            excerpt: excerpt(from: body),
            title: title,
            date: date,
            modifiedDate: modifiedDate,
            tags: tags,
            image: image
        )
    }

    private static func excerpt(from body: String) -> String {
        let paragraph = body
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { line in
                !line.isEmpty && !line.hasPrefix("#") && !line.hasPrefix("!") && !line.hasPrefix("```")
            } ?? ""

        let cleaned = paragraph
            .replacingOccurrences(of: #"\[([^\]]*)\]\([^\)]*\)"#, with: "$1", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if cleaned.count <= 200 {
            return cleaned
        }

        let truncated = String(cleaned.prefix(200))
        if let lastSpace = truncated.lastIndex(of: " ") {
            return String(truncated[..<lastSpace]) + "…"
        }
        return truncated + "…"
    }
}
