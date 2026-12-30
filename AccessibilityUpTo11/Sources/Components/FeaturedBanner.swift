import Ignite

@MainActor func featuredBanner(
    @HTMLBuilder content: () -> some HTML,
    @HTMLBuilder artwork: () -> some HTML
) -> some HTML {
    HStack(alignment: .center, spacing: DesignTokens.Spacing.postBannerGap) {
        content()
            .class("featured-banner-copy")
            .style(.flex, "1 1 16rem")
            .style(.minWidth, "0")
        artwork()
    }
    .class("featured-banner")
    .style(.flexWrap, "wrap")
}

extension HTML {
    @MainActor func featuredBannerStyle() -> some HTML {
        self.padding()
            .frame(width: .percent(100%))
            .background("var(--bs-secondary-bg)")
            .style(.border, "1px solid var(--bs-border-color)")
            .cornerRadius(8)
    }
}
