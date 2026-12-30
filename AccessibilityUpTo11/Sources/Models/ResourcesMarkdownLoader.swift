import Foundation

enum ResourcesMarkdownLoader {
    static func loadResources() -> ResourcesData {
        let path = "Resources/resources.md"
        let url = [path, "AccessibilityUpTo11/" + path]
            .first { FileManager.default.fileExists(atPath: $0) } ?? path
        do {
            return parse(try String(contentsOfFile: url, encoding: .utf8))
        } catch {
            print("Error loading resources: \(error)")
            return ResourcesData(sections: [])
        }
    }

    /// Each bullet starts with optional artwork, the main link and inline Markdown credits.
    /// Indented lines provide extra detail, including any secondary links.
    static func parse(_ markdown: String) -> ResourcesData {
        var sections: [ResourceSectionData] = []
        let itemPattern = #/^\* (?:!\[\]\(([^)]+)\) )?\[([^\]]+)\]\(([^)]+)\)\s*(.*)$/#
        let lines = markdown.components(separatedBy: .newlines)
        for (index, line) in lines.enumerated() {
            if line.hasPrefix("# ") {
                sections.append(ResourceSectionData(title: String(line.dropFirst(2))))
            } else if !sections.isEmpty, line.hasPrefix("## ") {
                let title = String(line.dropFirst(3))
                sections[sections.count - 1].subsections.append(ResourceSubsectionData(title: title))
            } else if !sections.isEmpty, let match = line.wholeMatch(of: itemPattern) {
                let detail = lines[(index + 1)...].prefix { $0.hasPrefix("  ") }
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .joined(separator: " ")
                sections[sections.count - 1].append(ResourceItem(
                    imagePath: match.1.map(String.init),
                    title: String(match.2),
                    url: String(match.3),
                    credit: String(match.4),
                    detail: detail
                ))
            }
        }
        return ResourcesData(sections: sections)
    }
}
