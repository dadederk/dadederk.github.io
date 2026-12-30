import Ignite

struct Resources: StaticPage {
    var title = "iOS Accessibility Resources"
    var description = "A curated collection of iOS accessibility books, articles, talks, tools, and guidance for building inclusive mobile apps."

    @MainActor var body: some HTML {
        VStack(alignment: .leading) {
            Text("Resources")
                .pageHeading(breakLongWords: true)

            Text("Books, talks and tools I’ve found useful for building accessible apps.")
                .padding(.bottom, DesignTokens.Spacing.introductionBottom)
                .class("text-break")

            ForEach(ResourcesMarkdownLoader.loadResources().sections) { section in
                ResourceSection(section: section)
            }
        }
    }
}
