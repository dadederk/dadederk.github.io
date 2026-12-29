import Foundation
import Ignite

struct About: StaticPage {
    var title = "About Dani Devesa Derksen-Staats"
    var description = "Meet Dani Devesa Derksen-Staats and explore his projects, writing, talks, podcasts, interviews and press coverage."
    var image: URL? { SiteMeta.imageURL("/Images/Site/Global/dani.jpg") }

    // These fragments are public links. Keep them independent of the visible headings.
    private enum Topic: String, CaseIterable {
        case indies = "community-projects"
        case offTopic = "off-topic"
        case publications, talks, podcasts
        case press = "in-the-press"

        var title: String {
            switch self {
            case .indies: "Sponsored by Indies"
            case .offTopic: "Off Topic"
            case .publications: "Publications"
            case .talks: "Talks"
            case .podcasts: PodcastsPage.heading
            case .press: "In the Press"
            }
        }
    }

    @MainActor var body: some HTML {
        let data = MoreContentData.loadContent()
        VStack(alignment: .leading) {
            BrandCopy.phrase(prefix: "About ", brandTitle: "Accessibility up to 11!")
                .pageHeading()

            actionRow {
                ForEach(Topic.allCases) { topic in
                    PillLink(title: topic.title, target: "#\(topic.rawValue)")
                }
            }
            .attribute("role", "navigation")
            .attribute("aria-label", "About page sections")
            .padding(.bottom, DesignTokens.Spacing.sectionVertical)

            // Give the query container a definite width directly inside VStack.
            Section { AuthorInfoPanel() }
                .class("author-profile-container")
                .frame(width: .percent(100%))

            ForEach(Topic.allCases) { topic in
                Divider()
                // Ignite's Section with a custom heading renders a div.
                Tag("section") {
                    content(for: topic, data: data)
                }
                .frame(width: .percent(100%))
                .id(topic.rawValue)
                .attribute("tabindex", "-1")
                .padding(.top, DesignTokens.Spacing.sectionVertical)
            }
        }
        .class("about-page")
    }

    @MainActor @HTMLBuilder private func content(for topic: Topic, data: MoreContentData) -> some HTML {
        switch topic {
        case .indies:
            CommunityProjectsSection(title: topic.title)
        case .offTopic:
            sectionHeading(topic, seeAll: "/off-topic")
            Text(OffTopicPage.pageDescription)
                .font(.body)
                .foregroundStyle(.secondary)
                .margin(.bottom, .none)
                .padding(.bottom, DesignTokens.Spacing.introductionBottom)

            let previews = OffTopicLoader.loadPosts().prefix(OffTopicLoader.aboutSectionLimit)
            if !previews.isEmpty {
                OffTopicGrid(posts: Array(previews))
            }
        case .publications:
            let hasMore = data.publications.count > MoreContentData.aboutSectionLimit
                || data.publications.contains { $0.preview != nil }
            sectionHeading(topic, seeAll: hasMore ? "/about/publications" : nil) {
                PublicationFeaturedSection(publications: data.publications, showInDialog: true)
                    .class("ms-auto")
            }
            previewGrid(data.publications) { ContentCard(publication: $0) }
        case .talks:
            // The archive also provides full descriptions when every talk fits here.
            let hasMore = data.talks.count > MoreContentData.aboutSectionLimit
                || data.talks.contains { $0.preview != nil }
            sectionHeading(topic, seeAll: hasMore ? "/about/talks" : nil)
            previewGrid(data.talks) { ContentCard(talk: $0) }
        case .podcasts:
            let hasMore = data.podcasts.count > MoreContentData.aboutSectionLimit
                || data.podcasts.contains { $0.preview != nil }
            sectionHeading(topic, seeAll: hasMore ? "/about/podcasts" : nil)
            previewGrid(data.podcasts) { ContentCard(podcast: $0) }
        case .press:
            sectionHeading(topic, seeAll: nil)
            cardGrid {
                ForEach(PressArticle.coverage) { article in
                    PressCard(article: article).width(4)
                }
            }
        }
    }

    @MainActor private func previewGrid<Item>(_ items: [Item], card: @escaping (Item) -> ContentCard) -> some HTML {
        cardGrid {
            ForEach(items.prefix(MoreContentData.aboutSectionLimit)) { item in
                card(item).width(4)
            }
        }
    }

    @MainActor private func sectionHeading(
        _ topic: Topic,
        seeAll target: String?,
        @HTMLBuilder trailing: () -> some HTML = { EmptyHTML() }
    ) -> some HTML {
        headingRow {
            Text(topic.title)
                .font(.title2)
                .fontWeight(.bold)
                .horizontalAlignment(.leading)
            if let target {
                Link("See All", target: target)
                    .attribute("aria-label", "See All \(topic == .offTopic ? "Off Topic posts" : topic.title)")
                    .font(.body)
            }
            trailing()
        }
    }
}
