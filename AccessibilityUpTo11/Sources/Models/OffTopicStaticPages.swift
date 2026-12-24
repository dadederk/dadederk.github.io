import Foundation
import Ignite

struct OffTopicStaticPages {
    @MainActor
    static func generateAllPages() -> [any StaticPage] {
        var pages: [any StaticPage] = [OffTopicPage()]
        for post in OffTopicLoader.loadPosts() {
            pages.append(OffTopicPostPage(post: post))
        }
        return pages
    }
}