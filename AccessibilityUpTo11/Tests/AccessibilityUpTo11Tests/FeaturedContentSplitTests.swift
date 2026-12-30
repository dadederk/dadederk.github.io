import XCTest
@testable import AccessibilityUpTo11

final class FeaturedContentSplitTests: XCTestCase {
    @MainActor
    func testQuotedMentionKeepsItsBannerAndAppearsOnceInFullCoverage() throws {
        let target = "https://example.com/roundup"
        let mentions = [
            FeaturedMention(title: "Award", target: "https://example.com/award"),
            FeaturedMention(title: "Roundup", target: target, quote: "A gem")
        ]
        let lead = FeaturedQuoteItem(text: "First", sourceTitle: "Newsletter", sourceTarget: "https://example.com/news")
        let split = FeaturedContentSplit.split(mentions: mentions, quotes: [lead])
        XCTAssertEqual(split.primary.mentions.map(\.title), ["Award"])
        let extra = FeaturedInBox(title: "More", mentions: split.additional.mentions)
        let quote = try XCTUnwrap(extra.quotes.first)
        XCTAssertEqual(quote.text, "A gem")
        XCTAssertEqual(quote.sourceTitle, "Roundup")
        XCTAssertEqual(quote.sourceTarget, target)
        let full = FeaturedInBox(title: "All", mentions: mentions, quotes: [lead, quote])
        XCTAssertEqual(full.quotes.map(\.text), ["First", "A gem"])
    }

    func testCodeReviewQuotesMatchTheOriginalDailyTips() throws {
        let posts = Days365Loader.loadPosts()
        let issues = [
            1: "24/#accessibility-hints",
            42: "26/#accessible-custom-tab-bars",
            148: "35/#multiple-accessibility-labels"
        ]

        for (day, issue) in issues {
            let post = try XCTUnwrap(posts.first { $0.dayNumber == day })
            let content = try XCTUnwrap(BlogFeaturedContentLoader.featuredContent(for: post.path))
            let split = FeaturedContentSplit.split(mentions: content.mentions, quotes: content.quotes)
            let target = "https://ioscodereview.com/issues/\(issue)"
            XCTAssertTrue(split.primary.quotes.contains { $0.sourceTarget == target && !$0.text.isEmpty }, post.path)
            XCTAssertFalse(split.primary.mentions.contains { $0.target == target }, post.path)
        }

        let colorTip = try XCTUnwrap(posts.first { $0.dayNumber == 52 })
        let content = BlogFeaturedContentLoader.featuredContent(for: colorTip.path)
        let targets = (content?.mentions.map(\.target) ?? []) + (content?.quotes.compactMap(\.sourceTarget) ?? [])
        XCTAssertFalse(targets.contains { $0.hasPrefix("https://ioscodereview.com/") })
    }

    func testQuotedFeaturesStayAheadOfMentionsAndOnlyTwoStayPrimary() {
        let split = FeaturedContentSplit.split(
            mentions: [
                FeaturedMention(title: "Quoted link", target: "https://example.com/a"),
                FeaturedMention(title: "Extra", target: "https://example.com/extra")
            ],
            quotes: [
                FeaturedQuoteItem(text: "First", sourceTitle: "A", sourceTarget: "https://example.com/a"),
                FeaturedQuoteItem(text: "Second", sourceTitle: "B", sourceTarget: "https://example.com/b"),
                FeaturedQuoteItem(text: "Third", sourceTitle: "C", sourceTarget: "https://example.com/c")
            ]
        )

        XCTAssertEqual(split.primary.quotes.map(\.text), ["First", "Second"])
        XCTAssertTrue(split.primary.mentions.isEmpty)
        XCTAssertEqual(split.additional.quotes.map(\.text), ["Third"])
        XCTAssertEqual(split.additional.mentions.map(\.title), ["Extra"])
    }

    func testTwoFeaturesStayTogether() {
        let split = FeaturedContentSplit.split(
            mentions: [
                FeaturedMention(title: "Same as quote", target: "https://example.com/a")
            ],
            quotes: [
                FeaturedQuoteItem(text: "First", sourceTitle: "A", sourceTarget: "https://example.com/a"),
                FeaturedQuoteItem(text: "Second", sourceTitle: "B", sourceTarget: "https://example.com/b")
            ]
        )

        XCTAssertEqual(split.primary.quotes.map(\.text), ["First", "Second"])
        XCTAssertTrue(split.primary.mentions.isEmpty)
        XCTAssertTrue(split.additional.isEmpty)
    }
}
