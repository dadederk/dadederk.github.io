import Foundation

/// The single-line image syntax supported by the site's Markdown renderer.
struct MarkdownImage {
    let path: String
    let alt: String

    init?(line: String) {
        guard line.hasPrefix("!["),
              let pattern = try? Regex(#"^!\[([^\]]*)\]\(([^)]+)\)"#),
              let match = line.firstMatch(of: pattern),
              let description = match[1].substring,
              let url = match[2].substring else { return nil }
        path = String(url)
        alt = String(description)
    }
}
