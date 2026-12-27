import Ignite

@MainActor @HTMLBuilder
func postContent(for path: String, @HTMLBuilder content: () -> some HTML) -> some HTML {
    let featured = BlogFeaturedContentLoader.featuredContent(for: path)
    let split = FeaturedContentSplit.split(
        mentions: featured?.mentions ?? [],
        quotes: featured?.quotes ?? []
    )

    if !split.primary.isEmpty {
        Section {
            FeaturedInBox(
                title: featured?.heading ?? "This post was featured in",
                mentions: split.primary.mentions,
                quotes: split.primary.quotes
            )
        }
        .padding(.bottom, DesignTokens.Spacing.postBannerGap)
        .style(.width, "100%")
    }

    Section {
        Section(content: content)
            .class("post-content")
            .horizontalAlignment(.leading)
    }
    .class("post-content-container")

    if !split.additional.isEmpty {
        Section {
            FeaturedInBox(
                title: FeaturedContentSplit.additionalHeading,
                mentions: split.additional.mentions,
                quotes: split.additional.quotes
            )
        }
        .padding(.top, DesignTokens.Spacing.postBannerGap)
        .style(.width, "100%")
    }
}
