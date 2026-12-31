import Ignite

struct SponsoredByIndiesBanner: HTML {
    @MainActor var body: some HTML {
        featuredBanner {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sectionHeadingBottom) {
                Text("Dani started Sponsored by Indies to help indie creators support community conferences. Attendees get free or discounted apps, games, books and tools with their tickets.")

                Tag("figure") {
                    // Ignite's Quote applies modifiers to a wrapper, leaving Bootstrap's
                    // larger blockquote text and bottom margin next to the credit.
                    Tag("blockquote") {
                        Text("“…the brilliant idea of bundling conference tickets with indie products to make them more valuable for attendees.”")
                            .margin(.bottom, .none)
                    }
                    .class("fst-italic")
                    .margin(.bottom, .none)

                    Tag("figcaption") {
                        Text {
                            "— Alex Ozun, "
                            Link("iOS Dev Weekly #777", target: "https://iosdevweekly.com/issues/777/")
                        }
                        .margin(.bottom, .none)
                        .class("text-body-secondary")
                    }
                    .class("mt-1")
                }

                PillLink(title: "Visit Sponsored by Indies", target: "https://sponsored.byindies.com/")
            }
        } artwork: {
            Section {
                Image(decorative: "/badges/sponsored-by-indies.svg")
                    .class("logo-light")
                Image(decorative: "/badges/sponsored-by-indies-dark.svg")
                    .class("logo-dark")
                Span {
                    Span("Sponsored").class("d-block", "fw-bold")
                    Span {
                        "by "
                        Span("indies.").class("indies-name")
                    }.class("indies-signature")
                }
            }
            .class("indies-wordmark")
            .attribute("aria-hidden", "true")
        }
        .featuredBannerStyle()
        .id("community-projects")
        .attribute("tabindex", "-1")
    }
}
