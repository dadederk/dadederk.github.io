import Foundation
import Ignite

struct OffTopicPage: StaticPage {
    private static let pageDescription = "Personal views on iOS development, AI, and the wider technology industry, not always about accessibility, but still part of the same journey."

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
                .font(.title1)
                .fontWeight(.bold)
                .class("text-break")
                .horizontalAlignment(.leading)
                .padding(.bottom, 10)

            Section {
                HStack(alignment: .bottom) {
                    Text("Posts")
                        .font(.title2)
                        .class("text-break")
                    ActionButton(title: "RSS Feed", target: "/off-topic-feed.rss", style: .primary)
                        .font(.body)
                }
                .style(.flexWrap, "wrap")
                .style(.gap, "0.5rem")
                .padding(.bottom)

                Text(Self.pageDescription)
                    .font(.body)
                    .class("text-break")
                    .foregroundStyle(.secondary)
                    .padding(.bottom)

                let allPosts = OffTopicLoader.loadPosts()

                if !allPosts.isEmpty {
                    Grid(alignment: .topLeading) {
                        ForEach(allPosts) { post in
                            OffTopicArticlePreview(post: post)
                                .width(4)
                        }
                    }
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