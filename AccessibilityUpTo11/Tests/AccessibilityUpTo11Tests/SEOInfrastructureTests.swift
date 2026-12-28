import XCTest
@testable import AccessibilityUpTo11

final class SEOInfrastructureTests: XCTestCase {
    func testArticleLayoutExcludesListingPages() {
        XCTAssertTrue(SiteMeta.isPostContentPage("/off-topic/example/"))
        for path in ["/off-topic", "/off-topic/", "/365-days-ios-accessibility/tag/voiceover/", "/about"] {
            XCTAssertFalse(SiteMeta.isPostContentPage(path), path)
        }
    }

    @MainActor func testOffTopicFallbackDescribesTheLogo() {
        let post = OffTopicPost(
            title: "Test post", author: "Dani", date: Date(), modifiedDate: nil, tags: [],
            image: nil, imageAlt: nil, content: "Body", excerpt: "Summary", preview: nil, fileName: "example.md"
        )
        let meta = MetaBuilder.offTopic(post)
        XCTAssertEqual(meta.image, SiteMeta.defaultImage)
        XCTAssertEqual(meta.imageAlt, SiteMeta.defaultImageAlt)
        XCTAssertEqual(meta.absoluteURL, "https://accessibilityupto11.com/off-topic/example/")
    }

    @MainActor func testOffTopicLeadImageAndExcerptReachSocialMetadata() throws {
        let post = try XCTUnwrap(OffTopicLoader.post(withSlug: "being-an-indie-dev-these-days"))
        let meta = MetaBuilder.offTopic(post)
        XCTAssertTrue(meta.image.hasSuffix("/IndieYear2026.png"))
        XCTAssertTrue(meta.imageAlt.contains("Xarra and RetroRapid"))
        XCTAssertTrue(post.content.hasPrefix("![\(meta.imageAlt)](\(meta.image))"))
        XCTAssertEqual(meta.description, post.excerpt)
    }

    func testCanonicalPageURLsMatchDirectoryHosting() {
        XCTAssertEqual(SiteMeta.canonicalPagePath("/"), "/")
        XCTAssertEqual(SiteMeta.canonicalPagePath("/about"), "/about/")
        XCTAssertEqual(SiteMeta.canonicalPagePath("about"), "/about/")
        XCTAssertEqual(SiteMeta.canonicalPagePath("/feed.rss"), "/feed.rss")
        XCTAssertEqual(
            SiteMeta.absolutePageURL(for: "/post/example"),
            "https://accessibilityupto11.com/post/example/"
        )
    }

    func testMetadataEscapingProtectsAttributeBoundaries() {
        let value = #"Use "Tailor VoiceOver" & test <content>"#
        XCTAssertEqual(
            HTMLMetadataEscaper.attribute(value),
            "Use &quot;Tailor VoiceOver&quot; &amp; test &lt;content&gt;"
        )
        XCTAssertEqual(
            HTMLMetadataEscaper.text("Accessibility & <iOS>"),
            "Accessibility &amp; &lt;iOS&gt;"
        )
    }

    func testCanonicalPublisherRewritesOnlyExistingInternalPages() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let about = root.appendingPathComponent("about", isDirectory: true)
        try FileManager.default.createDirectory(at: about, withIntermediateDirectories: true)
        try "ok".write(
            to: about.appendingPathComponent("index.html"),
            atomically: true,
            encoding: .utf8
        )
        addTeardownBlock {
            try? FileManager.default.removeItem(at: root)
        }

        let html = #"<a href="/about">About</a><a href="/about#bio">Bio</a><a href="/missing">Missing</a><a href="/feed.rss">RSS</a><a href="https://example.com">External</a>"#
        let rewritten = CanonicalURLPublisher.rewrite(html: html, buildDirectory: root)

        XCTAssertTrue(rewritten.contains(#"href="/about/"#))
        XCTAssertTrue(rewritten.contains(#"href="/about/#bio"#))
        XCTAssertTrue(rewritten.contains(#"href="/missing"#))
        XCTAssertTrue(rewritten.contains(#"href="/feed.rss"#))
        XCTAssertTrue(rewritten.contains(#"href="https://example.com"#))
    }

    @MainActor func testTopicIntroductionsCoverPriorityQueries() {
        XCTAssertTrue(Days365TagPage.topicIntroduction(for: "VoiceOver").contains("VoiceOver"))
        XCTAssertTrue(Days365TagPage.topicIntroduction(for: "accessibilityLabel").contains("accessibility labels"))
        XCTAssertTrue(Days365TagPage.topicIntroduction(for: "SwiftUI").contains("SwiftUI"))
    }

    func testArchivesKeepTheirRoutesButOnlyDistinctCollectionsAreIndexed() {
        for path in ["/tags", "/tags/a11y/", "/tags/swift-u-i", "/365-days-ios-accessibility/tag/accessibilityidentifier/",
                     "/365-days-ios-accessibility/tag/voiceover/page-2", "/apps/xarra/open/"] {
            XCTAssertFalse(ArchiveIndexing.shouldIndex(path: path), path)
        }
        for path in ["/blog/", "/tags/swift/", "/365-days-ios-accessibility/tag/voiceover/",
                     "/365-days-ios-accessibility/day-059/"] {
            XCTAssertTrue(ArchiveIndexing.shouldIndex(path: path), path)
        }
    }

    func testLegacyTagNamesRemainAvailableButHaveOneNavigationLabel() {
        for (alias, name) in [("accessibility identifier", "accessibilityIdentifier"),
                              ("speechPitch", "accessibilitySpeechPitch")] {
            let posts = Days365Loader.posts(withTag: alias)
            XCTAssertFalse(posts.isEmpty)
            XCTAssertEqual(posts.map(\.path), Days365Loader.posts(withTag: name).map(\.path))
            XCTAssertTrue(Days365Loader.isNavigationTag(name))
            XCTAssertFalse(Days365Loader.isNavigationTag(alias))
        }
    }

    @MainActor func testTopicGuidesLinkToExistingArticles() {
        let paths = Set(Days365Loader.loadPosts().map(\.path) + BlogSitemapEntry.loadAll().map(\.path))
        for (slug, points) in Days365TagPage.startingPoints {
            XCTAssertTrue(ArchiveIndexing.shouldIndex(path: "/365-days-ios-accessibility/tag/" + slug))
            XCTAssertFalse(points.isEmpty)
            for point in points {
                XCTAssertTrue(paths.contains(point.path), point.path)
            }
        }
    }

    @MainActor func testWorkedExampleHasAnIndependentSummaryAndOriginalSeriesLabel() throws {
        let tip = try XCTUnwrap(Days365Loader.post(withFileName: "day-227"))
        let meta = MetaBuilder.days365(tip)
        XCTAssertEqual(tip.title, "Day 227")
        XCTAssertTrue(meta.title.contains("VoiceOver reading order"))
        XCTAssertEqual(meta.description, tip.preview)
        XCTAssertFalse(tip.excerpt.contains("```"))
        XCTAssertTrue(tip.content.contains(".accessibilitySortPriority(3)"))
    }
}
