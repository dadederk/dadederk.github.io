import XCTest
@testable import AccessibilityUpTo11

final class PostPresentationTests: XCTestCase {
    @MainActor func testChildPagesMarkOnlyTheirParentSectionAsCurrent() async {
        let sections = ["/apps", "/about", "/blog", "/365-days-ios-accessibility", "/resources"]
        let cases = [
            "/apps/xarra/terms": "/apps",
            "/about/talks": "/about",
            "/off-topic": "/about",
            "/off-topic/example/": "/about",
            "/post/example": "/blog",
            "/tags/swift": "/blog",
            "/365-days-ios-accessibility/tag/voiceover": "/365-days-ios-accessibility"
        ]

        for (page, parent) in cases {
            let navigation = LogoNavBar(pagePath: page)
            for section in sections {
                let attributes = navigation.navLink("Link", path: section).attributes.description
                XCTAssertEqual(attributes.contains(#"class="active""#), section == parent, page)
                XCTAssertEqual(attributes.contains(#"aria-current="location""#), section == parent, page)
            }
        }
    }

    @MainActor func testNavigationLeavesExactMatchesToIgniteAndIgnoresUnrelatedPaths() async {
        for page in ["/", "/apps", "/about", "/about/", "/off-topic-feed.rss", "/about-us/team", "/apps2/example"] {
            let navigation = LogoNavBar(pagePath: page)
            for section in ["/apps", "/about"] {
                let attributes = navigation.navLink("Link", path: section).attributes.description
                XCTAssertFalse(attributes.contains("active"), page)
                XCTAssertFalse(attributes.contains("aria-current"), page)
            }
        }
    }

    func testReadingEstimateUsesIgnitesPaceAndHandlesShortPosts() {
        XCTAssertNil(ReadingEstimate(wordCount: 0))
        XCTAssertEqual(ReadingEstimate(wordCount: 1)?.summary, "1 word · 1 minute to read")
        XCTAssertEqual(ReadingEstimate(wordCount: 250)?.summary, "250 words · 1 minute to read")
        XCTAssertEqual(ReadingEstimate(wordCount: 251)?.summary, "251 words · 2 minutes to read")
    }

    func testReadingEstimateCountsTheSameWordsInMarkdownAndHTML() {
        let markdown = """
        ## What's new?
        > **Read** [this post](https://example.com/a-long-url) today.
        ![A long image description](image.jpg)
        """
        let html = """
        <h2>What's new?</h2>
        <blockquote><strong>Read</strong> <a href="https://example.com/a-long-url">this post</a> today.
        <img alt="A long image description" src="image.jpg"></blockquote>
        """
        XCTAssertEqual(ReadingEstimate(markdown: markdown)?.wordCount, 6)
        XCTAssertEqual(ReadingEstimate(html: html)?.wordCount, 6)
        XCTAssertNil(ReadingEstimate(html: "<p>&nbsp;</p>"))
    }
}

final class CardPreviewTests: XCTestCase {
    @MainActor func testCardCopyDoesNotReplaceShareText() async throws {
        let ai = try XCTUnwrap(OffTopicLoader.post(withSlug: "ai-software-engineering-job-market"))
        let preview = try XCTUnwrap(ai.preview)
        XCTAssertNotEqual(preview, ai.excerpt)
        XCTAssertEqual(MetaBuilder.offTopic(ai).description, SiteMeta.bestDescription(ai.excerpt))
        let tip = try XCTUnwrap(Days365Loader.loadPosts().first { $0.dayNumber == 233 })
        XCTAssertNotEqual(try XCTUnwrap(tip.preview), tip.excerpt)
    }

    func testAppAndPublicationPreviewsKeepFullDescriptions() throws {
        let app = try XCTUnwrap(AppsData.loadContent().apps.first { $0.slug == "xarra" })
        XCTAssertLessThan(try XCTUnwrap(app.preview).count, app.description.count)
        let publication = try XCTUnwrap(MoreContentData.loadContent().publications.first { $0.publisher == "Increment" })
        XCTAssertLessThan(try XCTUnwrap(publication.preview).count, publication.description.count)
    }
}
