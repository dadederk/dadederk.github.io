import Ignite

struct Days365AsArticlePreview: HTML {
    let post: Days365Data
    var isSubsection = true

    @MainActor var body: some HTML {
        ArticleCard(
            path: post.path,
            image: post.image ?? "/Images/Site/More Content/Talks/365DaysIOSAccessibility.webp",
            imageOpacity: post.image == nil ? 0.65 : 1,
            title: post.topicTitle,
            seriesLabel: post.title, summary: post.preview ?? post.excerpt,
            tags: post.tagLinks(), isSubsection: isSubsection
        )
    }
}
