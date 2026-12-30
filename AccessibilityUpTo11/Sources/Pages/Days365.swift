import Foundation
import Ignite

struct Days365Page: StaticPage {
    let pageNumber: Int

    var title: String {
        pageNumber == 1 ? "365 Days of iOS Accessibility" : "365 Days of iOS Accessibility - Page \(pageNumber)"
    }
    private let basePath = "/365-days-ios-accessibility"
    var path: String {
        ArchivePagination.path(basePath, page: pageNumber)
    }
    var description: String {
        pageNumber == 1
            ? "A year-long journey exploring iOS accessibility, one day at a time, with practical tips and implementation ideas."
            : "Page \(pageNumber) of #365DaysIOSAccessibility posts with practical iOS accessibility tips."
    }
    var image: URL? {
        let firstImage = Days365Loader.loadPosts().first(where: { $0.image != nil })?.image
        return SiteMeta.imageURL(firstImage)
    }

    var body: some HTML {
        VStack(alignment: .leading) {
            // Page heading
            Text("Tips and tricks to build accessible iOS apps")
                .pageHeading(breakLongWords: true)

            // Page header with RSS link
            Section {
                headingRow {
                    Text("#365DaysIOSAccessibility")
                        .font(.title2)
                        .class("text-break")

                    ActionButton(title: "RSS Feed", target: "/365-days-feed.rss", style: .primary)
                        .font(.body)
                }

                Text("A year-long journey exploring iOS accessibility, one day at a time. Each post shares practical insights, tips, and techniques to make your iOS apps more accessible.")
                    .font(.body)
                    .class("text-break")
                    .foregroundStyle(.secondary)

                let seriesFeatured = pageNumber == 1
                    ? BlogFeaturedContentLoader.featuredContent(for: "/365-days-ios-accessibility")
                    : nil
                let seriesSplit = FeaturedContentSplit.split(
                    mentions: seriesFeatured?.mentions ?? [],
                    quotes: seriesFeatured?.quotes ?? []
                )

                if pageNumber == 1, !seriesSplit.primary.isEmpty {
                    FeaturedInBox(
                        title: seriesFeatured?.heading ?? "This series was featured in",
                        mentions: seriesSplit.primary.mentions,
                        quotes: seriesSplit.primary.quotes
                    )
                    .padding(.bottom)
                    .style(.width, "100%")
                }

                let allPosts = Days365Loader.loadPosts()
                let postsPerPage = 15
                let startIndex = (pageNumber - 1) * postsPerPage
                let endIndex = min(startIndex + postsPerPage, allPosts.count)
                let postsToShow = Array(allPosts[startIndex..<endIndex])
                let totalPages = (allPosts.count + postsPerPage - 1) / postsPerPage

                if !postsToShow.isEmpty {
                    cardGrid {
                        ForEach(postsToShow) { post in
                            Days365AsArticlePreview(post: post)
                                .width(4)
                        }
                    }

                    ArchivePagination(
                        basePath: basePath, page: pageNumber, pageCount: totalPages,
                        range: startIndex..<endIndex, total: allPosts.count
                    )

                    Days365AllTagsSection()

                    if pageNumber == 1, !seriesSplit.additional.isEmpty {
                        FeaturedInBox(
                            title: FeaturedContentSplit.additionalHeading,
                            mentions: seriesSplit.additional.mentions,
                            quotes: seriesSplit.additional.quotes
                        )
                        .padding(.top, 32)
                        .style(.width, "100%")
                    }

                    Text {
                        "Special thanks to "
                        Link("Quintin Balsdon", target: "https://qbalsdon.github.io/about/")
                        " for helping extract the content from the original Twitter posts."
                    }
                    .font(.small)
                    .foregroundStyle(.secondary)
                    .padding(.top, 32)
                    .horizontalAlignment(.center)
                } else {
                    Text("No 365 days posts available yet.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
            .padding(.bottom)
        }
        .horizontalAlignment(.leading)
        .style(.overflowWrap, "anywhere")
    }
}
