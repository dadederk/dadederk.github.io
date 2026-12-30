import Ignite

/// The series and its topics both use an unnumbered first page.
struct ArchivePagination: HTML {
    let basePath: String
    let page: Int
    let pageCount: Int
    let range: Range<Int>
    let total: Int

    static func path(_ basePath: String, page: Int) -> String {
        page == 1 ? basePath : "\(basePath)/page-\(page)"
    }

    var body: some HTML {
        if pageCount > 1 {
            Tag("nav") {
                Text("Page \(page) of \(pageCount) · Showing \(range.lowerBound + 1)–\(range.upperBound) of \(total) posts")
                    .foregroundStyle(.secondary)

                // Keep the count outside the controls so links can wrap independently.
                actionRow {
                    if page > 1 {
                        Link("← Previous", target: Self.path(basePath, page: page - 1))
                            // Ignite 0.6 emits "previous" for .prev.
                            .attribute("rel", "prev")
                            .outlinePill()
                    }
                    if page < pageCount {
                        Link("Next →", target: Self.path(basePath, page: page + 1))
                            .relationship(.next)
                            .outlinePill()
                    }
                }
                .class("justify-content-center")
            }
            .attribute("aria-label", "Post pages")
            .class("w-100", "text-center")
            .padding(.top, DesignTokens.Spacing.sectionVertical)
        }
    }
}
