import Ignite

/// The title names the single link for the artwork and heading. Tags stay independent.
struct ArticleCard<TagContent: InlineElement>: HTML {
    let path: String
    let image: String?
    var imageOpacity: Double = 1
    let title: String
    var seriesLabel: String? = nil
    let summary: String
    var lineLimit: Int? = nil
    let tags: [TagContent]
    var isSubsection = false

    @MainActor var body: some HTML {
        Section {
            LinkGroup(target: path) {
                if let image {
                    Image(decorative: image)
                        .class("card-img-top")
                        .opacity(imageOpacity)
                }
                Section {
                    if let seriesLabel {
                        Text(seriesLabel)
                            .foregroundStyle(.secondary)
                            .margin(.bottom, .small)
                    }
                    Text(title)
                        .font(isSubsection ? .title3 : .title2)
                        .class("article-card-title")
                        .margin(.bottom, .none)
                }
                .class("card-header")
            }
            .class("article-card-link")

            Section {
                Text(summary)
                    .lineLimit(lineLimit)
                    .class("card-text")
                    .margin(.bottom, .none)
            }
            .class("card-body")

            if !tags.isEmpty {
                Section {
                    postTagRow(tags, spacing: 4)
                }
                .class("card-footer")
            }
        }
        .class("card", "article-card", "text-break")
    }
}

// Keep the card directly inside Ignite's grid column. ArticlePreview adds an
// intervening div that prevents the header and footer from sharing row tracks.
extension ArticleCard where TagContent == Link {
    @MainActor init(article: Article, isSubsection: Bool = false) {
        let preview = article.metadata["preview"] as? String
        self.init(
            path: article.path, image: article.image, title: article.title,
            summary: preview ?? article.description, lineLimit: preview == nil ? 8 : nil,
            tags: article.tagLinks() ?? [], isSubsection: isSubsection
        )
    }
}
