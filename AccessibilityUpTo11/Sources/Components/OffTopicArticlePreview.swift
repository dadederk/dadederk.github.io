import Foundation
import Ignite

struct OffTopicArticlePreview: HTML {
    let post: OffTopicPost

    var body: some HTML {
        ArticleCard(
            path: post.path, image: post.image, title: post.title,
            summary: post.preview ?? post.excerpt, isSubsection: true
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
