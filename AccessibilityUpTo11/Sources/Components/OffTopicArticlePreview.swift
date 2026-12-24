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
            .font(.title2)
            .class("text-break")
            .foregroundStyle(.body)
        }
    }
}