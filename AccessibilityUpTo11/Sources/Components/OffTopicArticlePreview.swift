import Foundation
import Ignite

struct OffTopicArticlePreview: HTML {
    let post: OffTopicPost

    var body: some HTML {
        Card(imageName: post.image) {
            Text(post.excerpt)
                .lineLimit(8)
                .class("text-break")
                .margin(.bottom, .none)
        } header: {
            Text {
                Link(post.title, target: post.path)
            }
            .font(.title3)
            .class("text-break")
            .foregroundStyle(.body)
        }
    }
}

/// Fill short collections and keep larger collections at three previews per row.
struct OffTopicGrid: HTML {
    let posts: [OffTopicPost]

    var body: some HTML {
        cardGrid {
            ForEach(posts) { post in
                OffTopicArticlePreview(post: post)
                    .width(posts.count == 1 ? 12 : posts.count == 2 ? 6 : 4)
            }
        }
    }
}
