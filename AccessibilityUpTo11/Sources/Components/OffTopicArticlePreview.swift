import Foundation
import Ignite

extension OffTopicPost {
    @MainActor var tagBadges: [Badge] {
        tags.map { Badge($0) }
    }
}

struct OffTopicArticlePreview: HTML {
    let post: OffTopicPost

    var body: some HTML {
        ArticleCard(
            path: post.path, image: post.image, title: post.title,
            summary: post.preview ?? post.excerpt, tags: post.tagBadges, isSubsection: true
        )
    }
}

struct OffTopicGrid: HTML {
    let posts: [OffTopicPost]

    var body: some HTML {
        cardGrid {
            ForEach(posts) { post in
                OffTopicArticlePreview(post: post)
                    .width(4)
            }
        }
    }
}
