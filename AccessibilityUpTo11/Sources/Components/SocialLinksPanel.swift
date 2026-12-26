import Ignite

/// Social profiles shown beneath the author bio.
struct SocialLinksPanel: HTML {
    @MainActor var body: some HTML {
        HStack(alignment: .center) {
            Text("Let’s connect!")
                .fontWeight(.semibold)
            Link("Twitter", target: "https://twitter.com/dadederk")
            Link("Mastodon", target: "https://iosdev.space/@dadederk")
            Link("BlueSky", target: "https://bsky.app/profile/dadederk.bsky.social")
            Link("Threads", target: "https://www.threads.com/@dadederk")
            Link("LinkedIn", target: "https://www.linkedin.com/in/danieldevesa/")
            Link("GitHub", target: "https://github.com/dadederk")
        }
        .style(.flexWrap, "wrap")
    }
}
