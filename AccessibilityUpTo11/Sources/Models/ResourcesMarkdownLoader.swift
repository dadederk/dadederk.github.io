import Foundation

enum ResourcesMarkdownLoader {
    static let resources = RequiredContent {
        try load(at: URL(fileURLWithPath: "Resources/resources.md"))
    }

    static func load(at file: URL) throws -> ResourcesData {
        let markdown = try String(contentsOf: file, encoding: .utf8)
        return try parse(markdown, source: file)
    }

    /// Each bullet starts with optional artwork, the main link and inline Markdown credits.
    /// Indented lines provide extra detail, including any secondary links.
    static func parse(_ markdown: String, source: URL = URL(fileURLWithPath: "Resources/resources.md")) throws -> ResourcesData {
        var sections: [ResourceSectionData] = []
        let itemPattern = #/^\* (?:!\[\]\(([^)]+)\) )?\[([^\]]+)\]\(([^)]+)\)\s*(.*)$/#
        let lines = markdown.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
        var index = 0
        while index < lines.count {
            let line = lines[index]
            defer { index += 1 }
            if line.hasPrefix("# ") {
                sections.append(ResourceSectionData(title: line.dropFirst(2).trimmingCharacters(in: .whitespaces)))
            } else if !sections.isEmpty, line.hasPrefix("## ") {
                let title = line.dropFirst(3).trimmingCharacters(in: .whitespaces)
                sections[sections.count - 1].subsections.append(ResourceSubsectionData(title: title))
            } else if !sections.isEmpty, let match = line.wholeMatch(of: itemPattern) {
                let details = lines[(index + 1)...].prefix { $0.hasPrefix("  ") }
                for (offset, detail) in details.enumerated() where detail.trimmingCharacters(in: .whitespaces).hasPrefix("* ") {
                    throw ContentError(source, "Unexpected indented resource on line \(index + offset + 2)")
                }
                guard let url = URL(string: String(match.3)), url.scheme == "https", url.host != nil else {
                    throw ContentError(source, "Invalid resource URL on line \(index + 1)")
                }
                sections[sections.count - 1].append(ResourceItem(
                    imagePath: match.1.map(String.init),
                    title: String(match.2),
                    url: String(match.3),
                    credit: String(match.4),
                    detail: details.map { $0.trimmingCharacters(in: .whitespaces) }.joined(separator: " ")
                ))
                index += details.count
            } else if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                throw ContentError(source, "Invalid resource on line \(index + 1)")
            }
        }
        guard !sections.isEmpty, sections.allSatisfy({ section in
            !section.title.isEmpty && !section.subsections.isEmpty &&
                section.subsections.allSatisfy { !$0.title.isEmpty && !$0.items.isEmpty }
        }) else { throw ContentError(source, "Empty resource section") }
        return ResourcesData(sections: sections)
    }
}
