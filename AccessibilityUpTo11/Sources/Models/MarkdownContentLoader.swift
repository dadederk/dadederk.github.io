import Foundation
import Ignite

// MARK: - Markdown Content Loader

struct MarkdownContentLoader {
    
    static func loadMoreContent() -> MoreContentData {
        let publications = loadPublications()
        let talks = loadTalks()
        let podcasts = loadPodcasts()
        
        return MoreContentData(
            publications: publications,
            talks: talks,
            podcasts: podcasts
        )
    }
    
    static let items = RequiredContent {
        try ContentFiles.load("MoreContentData") { file in
            try parseMarkdownContent(String(contentsOf: file, encoding: .utf8))
        }.sorted(by: MoreContentData.ContentItem.displayOrder)
    }

    static func loadAllContentItems() -> [MoreContentData.ContentItem] { items.value }

    private static func loadPublications() -> [PublicationItem] {
        items.value.filter { $0.type == .publication }.map { contentData in
            PublicationItem(
                preview: contentData.preview,
                title: contentData.title,
                subtitle: contentData.subtitle,
                description: contentData.description,
                publisher: contentData.publisher ?? "",
                imagePath: contentData.imagePath ?? "",
                imageDescription: contentData.imageDescription ?? "",
                actions: contentData.actions,
                featuredContent: BlogFeaturedContentLoader.featuredPublicationContent(matching: contentData.title)
            )
        }
    }

    private static func loadTalks() -> [TalkItem] {
        items.value.filter { $0.type == .talk }.map { contentData in
            TalkItem(
                title: contentData.title,
                subtitle: contentData.subtitle ?? "",
                description: contentData.description,
                preview: contentData.preview,
                imagePath: contentData.imagePath,
                imageDescription: contentData.imageDescription,
                actions: contentData.actions
            )
        }
    }

    private static func loadPodcasts() -> [PodcastItem] {
        items.value.filter { $0.type == .podcast }.map { contentData in
            PodcastItem(
                title: contentData.title,
                subtitle: contentData.subtitle ?? "",
                description: contentData.description,
                preview: contentData.preview,
                imagePath: contentData.imagePath,
                imageDescription: contentData.imageDescription,
                actions: contentData.actions
            )
        }
    }

    static func parseMarkdownContent(_ markdown: String) -> MoreContentData.ContentItem? {
        let sections = markdown.components(separatedBy: "---")
        guard sections.count >= 3, sections[0].isEmpty else { return nil }
        let content = sections.dropFirst(2).joined(separator: "---").trimmingCharacters(in: .whitespacesAndNewlines)

        var metadata: [String: String] = [:]
        var actions: [[String: String]] = []
        var inActions = false
        for line in sections[1].components(separatedBy: .newlines) {
            var field = line.trimmingCharacters(in: .whitespaces)
            if field.isEmpty || field.hasPrefix("#") { continue }
            if field == "actions:" {
                inActions = true
                continue
            }
            if !line.hasPrefix(" ") { inActions = false }
            if inActions && field.hasPrefix("- ") {
                field.removeFirst(2)
                actions.append([:])
            }
            guard let colon = field.firstIndex(of: ":") else { return nil }
            let key = field[..<colon].trimmingCharacters(in: .whitespaces)
            var value = field[field.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            if value.hasPrefix("\"") && value.hasSuffix("\"") {
                value = String(value.dropFirst().dropLast())
            }
            if inActions {
                guard !actions.isEmpty else { return nil }
                actions[actions.count - 1][key] = value
            } else {
                metadata[key] = value
            }
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard let type = MoreContentData.ContentItem.Kind(rawValue: metadata["type"] ?? ""),
              let title = metadata["title"], !title.isEmpty, !content.isEmpty,
              let date = metadata["date"].flatMap({ formatter.date(from: $0) }),
              !actions.isEmpty else { return nil }
        var links: [ActionItem] = []
        for action in actions {
            guard let label = action["title"], !label.isEmpty,
                  let target = action["target"], !target.isEmpty,
                  let style = action["style"], !style.isEmpty else { return nil }
            links.append(ActionItem(title: label, target: target, style: style))
        }

        return MoreContentData.ContentItem(
            type: type,
            title: title,
            subtitle: metadata["subtitle"],
            description: content,
            preview: metadata["preview"],
            publisher: metadata["publisher"],
            imagePath: metadata["imagePath"],
            imageDescription: metadata["imageDescription"],
            actions: links,
            date: date,
            appendToArchive: metadata["appendToArchive"] == "true"
        )
    }
}
