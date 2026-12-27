import Foundation
import Ignite

struct BlogPostLayout: ArticlePage {
    @MainActor var body: some HTML {
        let meta = MetaBuilder.article(article)
        let modifiedDate = BlogSitemapEntry.loadAll()
            .first { $0.path == article.path }?
            .lastModifiedDate ?? article.date
        let structuredData = BlogPostingStructuredData.json(
            for: .init(
                headline: meta.title,
                description: meta.description,
                authorName: article.author ?? "Dani Devesa Derksen-Staats",
                authorURL: SiteMeta.authorPageURL,
                datePublished: article.date,
                dateModified: modifiedDate,
                pageURL: SiteMeta.absolutePageURL(for: article.path),
                keywords: article.tags?.joined(separator: ", ") ?? "",
                imagePath: meta.image,
                articleSection: "Technology"
            )
        )

        // Per-article meta is handled in MainLayout via MetaBuilder; JSON-LD remains here.
        Script(code: structuredData)
            .attribute("type", "application/ld+json")

        VStack(alignment: .leading) {
            PostHeader(
                title: article.title,
                date: article.date,
                author: article.author,
                tags: article.tagLinks() ?? [],
                readingEstimate: ReadingEstimate(html: article.text)
            )

            postContent(for: article.path) {
                article.text
            }

            Section {
                SupportWorkBox()
            }
            .padding(.top, 24)
            .style(.width, "100%")
            
            // Related articles section
            @Environment(\.articles) var articles
            let relatedArticles = Article.relatedArticles(for: article, from: articles.all)
            RelatedArticlesSection(relatedArticles: relatedArticles)
            
            // Article footer
            Section {
                Divider()
                    .padding(.vertical)
                
                Text("Published on \(article.date.formatted(date: .complete, time: .omitted))")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .horizontalAlignment(.leading)

                Text {
                    "Content © Daniel Devesa Derksen-Staats on "
                    Link("Accessibility up to 11!", target: SiteMeta.baseURL)
                    " is licensed under "
                    Link("CC BY 4.0", target: SiteMeta.contentLicenseURL)
                    ". "
                    Link("License details", target: SiteMeta.contentLicensePath)
                }
                .font(.body)
                .foregroundStyle(.secondary)
                .horizontalAlignment(.leading)
            }
        }
        .horizontalAlignment(.leading)
        .style(.overflowWrap, "anywhere")
    }

}
