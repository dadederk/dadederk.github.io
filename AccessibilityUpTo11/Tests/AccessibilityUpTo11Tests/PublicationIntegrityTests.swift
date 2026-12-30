import XCTest
@testable import AccessibilityUpTo11

final class PublicationIntegrityTests: XCTestCase {
    private func temporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return directory
    }

    func testRequiredInputsAreValid() throws {
        try ContentFiles.validate()
    }

    func testMissingAndMalformedResourcesStopPublication() throws {
        let file = try temporaryDirectory().appendingPathComponent("resources.md")
        XCTAssertThrowsError(try ResourcesMarkdownLoader.load(at: file))
        for markdown in [
            "", "# Empty", "# Apple\n## Books\n* broken", "# Apple\n* [Link](bad)",
            "# Apple\n  Orphan detail\n* [Link](https://example.org)",
            "# Apple\n* [Link](https://example.org)\n  * [Lost](https://example.org)"
        ] {
            try markdown.write(to: file, atomically: true, encoding: .utf8)
            let source = RequiredContent { try ResourcesMarkdownLoader.load(at: file) }
            XCTAssertThrowsError(try source.validate()) { error in
                XCTAssertTrue(error.localizedDescription.contains("resources.md"))
            }
        }
    }

    func testInvalidPostCannotDisappearFromCollection() throws {
        let directory = try temporaryDirectory()
        let read = { try ContentFiles.load(directory.path, parse: Days365Loader.parseMarkdownFile(at:)) }
        XCTAssertThrowsError(try read())
        let valid = "---\ntitle: Day 1\ndate: 2026-01-02\n---\nBody"
        try valid.write(to: directory.appendingPathComponent("day-001.md"), atomically: true, encoding: .utf8)
        XCTAssertEqual(try read().map(\.dayNumber), [1])
        let bad = directory.appendingPathComponent("day-002.md")
        for text in ["broken", valid, "---\ntitle: Day 2\ndate: invalid\n---\nBody"] {
            try text.write(to: bad, atomically: true, encoding: .utf8)
            XCTAssertThrowsError(try read()) { error in
                XCTAssertTrue(error.localizedDescription.contains("day-002.md"))
            }
        }
    }

    func testMalformedCollaborationDoesNotDropItsAction() {
        let source = """
        ---
        title: A talk
        type: talk
        actions:
          - title: Watch
            target: https://example.com
            style: primary
        date: 2026-01-01
        ---
        Some text
        """
        XCTAssertEqual(MarkdownContentLoader.parseMarkdownContent(source)?.actions.first?.title, "Watch")
        XCTAssertNil(MarkdownContentLoader.parseMarkdownContent(source.replacingOccurrences(of: "target:", with: "typo:")))
        XCTAssertNil(MarkdownContentLoader.parseMarkdownContent(source.replacingOccurrences(of: "type: talk", with: "type: typo")))
    }

    func testNumberedSeriesTitleIsIndependentOfSearchOverride() throws {
        let file = try temporaryDirectory().appendingPathComponent("day-001.md")
        try "---\ntitle: Day 1\nseoTitle: Search headline\ndate: 2026-01-01\n---\nTip"
            .write(to: file, atomically: true, encoding: .utf8)
        let tip = try XCTUnwrap(Days365Loader.parseMarkdownFile(at: file))
        XCTAssertEqual(tip.seoTitle, "Search headline")
        XCTAssertEqual(tip.seriesTitle, "Day 1: " + tip.topicTitle)
        XCTAssertNotEqual(tip.topicTitle, tip.seoTitle)
    }

    func testTagIndexMatchesEveryTagWithNoDuplicatePosts() {
        XCTAssertEqual(Days365Loader.tagPath(for: " #Dynamic Type "), "/365-days-ios-accessibility/tag/dynamic-type")
        XCTAssertEqual(Days365Loader.extractHashtags(from: "👩🏻‍💻 #VoiceOver"), ["VoiceOver"])
        let tags = Days365Loader.allTags()
        XCTAssertEqual(Set(tags.map { Days365Loader.tagSlug(for: $0) }).count, tags.count)
        for tag in tags {
            let posts = Days365Loader.posts(withTag: tag)
            XCTAssertFalse(posts.isEmpty, tag)
            XCTAssertEqual(Set(posts.map(\.id)).count, posts.count, tag)
            XCTAssertEqual(posts.map(\.dayNumber), posts.map(\.dayNumber).sorted(by: >), tag)
        }
    }

    @MainActor func testPaginationKeepsUnnumberedFirstPage() async {
        for base in ["/365-days-ios-accessibility", Days365Loader.tagPath(for: "VoiceOver")] {
            XCTAssertEqual(ArchivePagination.path(base, page: 1), base)
            XCTAssertEqual(ArchivePagination.path(base, page: 2), base + "/page-2")
        }
    }

    func testEnclosuresUsePublishedBytesAndRejectStaleMetadata() throws {
        let directory = try temporaryDirectory()
        try FileManager.default.createDirectory(at: directory.appendingPathComponent("Images"), withIntermediateDirectories: true)
        let path = "/Images/A & B.jpg"
        let file = directory.appendingPathComponent(path)
        let feed = directory.appendingPathComponent("feed.rss")
        let bytes = Data([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 1])
        try bytes.write(to: file)
        let image = try FeedEnclosure(path: path, in: directory)
        XCTAssertEqual(image.mimeType, "image/png")
        XCTAssertEqual(image.length, bytes.count)
        XCTAssertTrue(image.xml.contains("A%20&amp;%20B.jpg"))
        func check(_ xml: String) throws {
            try "<rss><channel><item>\(xml)</item></channel></rss>"
                .write(to: feed, atomically: true, encoding: .utf8)
            try FeedValidator(directory: directory).validate("feed.rss")
        }
        try check(image.xml)
        XCTAssertThrowsError(try check(image.xml.replacingOccurrences(of: "image/png", with: "image/jpeg")))
        XCTAssertThrowsError(try check(image.xml.replacingOccurrences(of: "length=", with: "size=")))
        try Data([0xff, 0xd8, 0xff, 0xe0]).write(to: file)
        XCTAssertEqual(try FeedEnclosure(path: path, in: directory).mimeType, "image/jpeg")
        XCTAssertThrowsError(try check(image.xml))
        try Data("invalid".utf8).write(to: file)
        XCTAssertThrowsError(try FeedEnclosure(path: path, in: directory))
        try FileManager.default.removeItem(at: file)
        XCTAssertThrowsError(try check(image.xml))
    }

    func testLegacyArtworkStillResolvesInPreviewAndOptimisedBuilds() throws {
        for optimised in [false, true] {
            let directory = try temporaryDirectory()
            let folders = optimised ? ["Images/Site", "Images/Optimized/Site"] : ["Images/Site"]
            for parent in folders {
                let folder = directory.appendingPathComponent(parent + "/MoreContent/Talks")
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                try Data([1]).write(to: folder.appendingPathComponent("image.png"))
            }
            try LegacyArtworkPublisher.publish(in: directory)
            for parent in folders {
                let file = directory.appendingPathComponent(parent + "/More Content/Talks/image.png")
                XCTAssertEqual(try Data(contentsOf: file), Data([1]))
            }
        }
    }
}
