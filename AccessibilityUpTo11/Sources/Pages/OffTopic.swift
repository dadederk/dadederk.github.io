import Foundation
import Ignite

struct OffTopicPage: StaticPage {
    static let pageDescription = "Personal views on iOS development, AI, and the wider technology industry, not always about accessibility, but still part of the same journey."

    var title = "Off Topic"
    var path = "/off-topic"
    var description = pageDescription
    var image: URL? {
        let firstImage = OffTopicLoader.loadPosts().first(where: { $0.image != nil })?.image
        return SiteMeta.imageURL(firstImage)
    }

    var body: some HTML {
        VStack(alignment: .leading) {
            Text("Off Topic")
                .pageHeading(breakLongWords: true)

            Section {
                headingRow {
                    Text("Posts")
                        .font(.title2)
                        .class("text-break")
                    ActionButton(title: "RSS Feed", target: "/off-topic-feed.rss", style: .primary)
                        .font(.body)
                }

                Text(Self.pageDescription)
                    .font(.body)
                    .class("text-break")
                    .foregroundStyle(.secondary)
                    .margin(.bottom, .none)
                    .padding(.bottom, DesignTokens.Spacing.introductionBottom)

                let allPosts = OffTopicLoader.loadPosts()

                if !allPosts.isEmpty {
                    OffTopicGrid(posts: allPosts)
                } else {
                    Text("No posts yet.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
        }
    }
}