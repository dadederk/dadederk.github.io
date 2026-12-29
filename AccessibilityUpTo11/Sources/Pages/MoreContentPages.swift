import Foundation
import Ignite

struct PublicationsPage: StaticPage {
    var title = "Publications"
    var path = "/about/publications"
    var description = "Books, articles and newsletters by Dani Devesa Derksen-Staats on building accessible iOS apps."
    var image: URL? { SiteMeta.imageURL("/Images/Site/Global/dani.jpg") }

    @MainActor var body: some HTML {
        let publications = MoreContentData.loadContent().publications
        MoreContentCatalog(
            heading: title,
            intro: description,
            path: path,
            content: VStack(alignment: .leading) {
                cardGrid {
                    ForEach(publications) { publication in
                        ContentCard(publication: publication, context: .archive)
                            .width(4)
                    }
                }
                PublicationFeaturedSection(publications: publications)
            }
        )
    }
}

struct TalksPage: StaticPage {
    var title = "Talks"
    var path = "/about/talks"
    var description = "Conference talks by Dani Devesa Derksen-Staats on iOS accessibility."
    var image: URL? { SiteMeta.imageURL("/Images/Site/Global/dani.jpg") }

    @MainActor var body: some HTML {
        let talks = MoreContentData.loadContent().talks
        MoreContentCatalog(
            heading: title,
            intro: description,
            path: path,
            content: cardGrid {
                ForEach(talks) { talk in
                    ContentCard(talk: talk, context: .archive)
                        .width(4)
                }
            }
        )
    }
}

struct PodcastsPage: StaticPage {
    nonisolated static let heading = "Podcasts & Interviews"
    var title = PodcastsPage.heading
    var path = "/about/podcasts"
    var description = "Podcast episodes and interviews with Dani Devesa Derksen-Staats about accessibility and developing apps for Apple platforms."
    var image: URL? { SiteMeta.imageURL("/Images/Site/Global/dani.jpg") }

    @MainActor var body: some HTML {
        let podcasts = MoreContentData.loadContent().podcasts
        MoreContentCatalog(
            heading: title,
            intro: description,
            path: path,
            content: cardGrid {
                ForEach(podcasts) { podcast in
                    ContentCard(podcast: podcast, context: .archive)
                        .width(4)
                }
            }
        )
    }
}

struct PublicationFeaturedSection: HTML {
    let publications: [PublicationItem]
    var showInDialog = false

    var body: some HTML {
        let quotes = publications.flatMap { publication in
            publication.featuredContent?.quotes.map { quote in
                FeaturedQuoteItem(
                    text: quote.text,
                    sourceTitle: quote.sourceTitle,
                    sourceTarget: quote.sourceTarget,
                    subject: publication.title,
                    subjectTarget: publication.actions.first { $0.style == "primary" }?.target
                        ?? publication.actions.first?.target
                )
            } ?? []
        }
        let mentions = publications.flatMap { publication in
            publication.featuredContent?.mentions ?? []
        }
        let split = FeaturedContentSplit.split(mentions: mentions, quotes: quotes)

        if showInDialog {
            if !quotes.isEmpty || !mentions.isEmpty {
                FeaturedInBox(title: "Publications featured in", mentions: mentions, quotes: quotes)
                    .dialog(id: "publication-coverage", subject: "Publications")
            }
        } else if !split.primary.isEmpty {
            FeaturedInBox(
                title: "Publications featured in",
                mentions: split.primary.mentions,
                quotes: split.primary.quotes
            )
            .padding(.top)
            .style(.width, "100%")
        }
        if !showInDialog && !split.additional.isEmpty {
            FeaturedInBox(
                title: FeaturedContentSplit.additionalHeading,
                mentions: split.additional.mentions,
                quotes: split.additional.quotes
            )
            .padding(.top)
            .style(.width, "100%")
        }
    }
}

private struct MoreContentCatalog<Content: HTML>: HTML {
    let heading: String
    let intro: String
    let path: String
    let content: Content

    var body: some HTML {
        let breadcrumbData = BreadcrumbListStructuredData.json(
            crumbs: BreadcrumbListStructuredData.aboutSectionCrumbs(name: heading, path: path)
        )

        Script(code: breadcrumbData)
            .attribute("type", "application/ld+json")

        VStack(alignment: .leading) {
            Section {
                Link(target: "/about") {
                    Span("← Back to About")
                }
                .style(.textDecoration, "none")
                .foregroundStyle(.secondary)
                .horizontalAlignment(.leading)
            }
            .horizontalAlignment(.leading)
            .padding(.bottom)

            Text(heading)
                .pageHeading(breakLongWords: true)

            Text(intro)
                .font(.body)
                .horizontalAlignment(.leading)
                .padding(.bottom, DesignTokens.Spacing.introductionBottom)

            content
        }
    }
}
