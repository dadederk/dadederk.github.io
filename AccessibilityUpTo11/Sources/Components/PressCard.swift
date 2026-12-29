import Ignite

struct PressCard: HTML {
    let article: PressArticle

    @MainActor var body: some HTML {
        Card {
            Text {
                Link(article.title, target: article.url)
                    .attribute("lang", "es")
                    .attribute("hreflang", "es")
                    .class("stretched-link")
                    .foregroundStyle(.body)
            }
            .font(.title3)
            .class("fs-5")
            .margin(.bottom, .small)

            Text(article.outlet)
                .fontWeight(.semibold)
                .class("mt-auto")
                .margin(.bottom, .none)
            Text("\(article.date) · Spanish")
                .foregroundStyle(.secondary)
                .margin(.bottom, .none)
        }
        .class("article-card", "press-card", "text-break")
    }
}
