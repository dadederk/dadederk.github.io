import Foundation
import Ignite

struct OffTopicPostPage: StaticPage {
    let post: OffTopicPost

    var title: String { post.title }
    var path: String { post.path }
    var description: String {
        guard !post.excerpt.isEmpty else { return "" }
        return SiteMeta.metaDescription(post.excerpt)
    }

    var image: URL? {
        SiteMeta.imageURL(post.image)
    }

    var body: some HTML {
        let meta = MetaBuilder.page(
            title: post.title,
            description: description,
            path: post.path,
            image: post.image,
            imageAlt: post.title,
            type: .article
        )
        let structuredData = BlogPostingStructuredData.json(
            for: .init(
                headline: post.title,
                description: meta.description,
                authorName: post.author.isEmpty ? "Dani Devesa Derksen-Staats" : post.author,
                authorURL: SiteMeta.authorPageURL,
                datePublished: post.date,
                dateModified: post.modifiedDate ?? post.date,
                pageURL: SiteMeta.absolutePageURL(for: post.path),
                keywords: post.tags.joined(separator: ", "),
                imagePath: meta.image,
                articleSection: "Off Topic"
            )
        )

        Script(code: structuredData)
            .attribute("type", "application/ld+json")

        let breadcrumbData = BreadcrumbListStructuredData.json(
            crumbs: [
                .init(name: "Home", url: SiteMeta.absolutePageURL(for: "/")),
                .init(name: "Off Topic", url: SiteMeta.absolutePageURL(for: "/off-topic")),
                .init(name: post.title, url: SiteMeta.absolutePageURL(for: post.path)),
            ]
        )
        Script(code: breadcrumbData)
            .attribute("type", "application/ld+json")

        VStack(alignment: .leading) {
            Section {
                Link("Off Topic", target: "/off-topic")
                    .foregroundStyle(.primary)
                    .font(.body)
                    .class("text-break")
                    .horizontalAlignment(.leading)
            }
            .horizontalAlignment(.leading)

            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text(post.title)
                        .font(.title1)
                        .fontWeight(.bold)
                        .class("text-break")
                        .horizontalAlignment(.leading)

                    Text(post.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .horizontalAlignment(.leading)

                    if !post.author.isEmpty {
                        HStack {
                            Text("By ")
                                .font(.body)
                                .foregroundStyle(.secondary)
                            Link(post.author, target: "/about")
                                .font(.body)
                                .foregroundStyle(.primary)
                        }
                        .horizontalAlignment(.leading)
                    }
                }
                .horizontalAlignment(.leading)
            }
            .padding(.bottom, 24)

            Section {
                MarkdownRenderer(content: post.content)
                    .class("post-content")
                    .horizontalAlignment(.leading)
            }

            Section {
                SupportWorkBox()
            }
            .padding(.top, 24)

            Section {
                VStack(alignment: .leading) {
                    Divider()
                        .padding(.vertical)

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
                }
                .horizontalAlignment(.leading)
            }
        }
    }
}