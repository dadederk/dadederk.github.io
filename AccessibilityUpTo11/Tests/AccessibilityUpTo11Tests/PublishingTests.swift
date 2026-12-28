import XCTest
@testable import AccessibilityUpTo11

final class PublishingTests: XCTestCase {
    private func temporaryBuild() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return directory
    }

    func testRetiredDailyTagsKeepBookmarksWithoutOverwritingLivePages() throws {
        let build = try temporaryBuild()
        let series = build.appendingPathComponent("365-days-ios-accessibility")
        let tags = series.appendingPathComponent("tag")
        let targets = ["accessibilityidentifier", "swiftui", "grouping", "haptics",
                       "accessibilitycontainertype", "accessibilityelement",
                       "hig", "control-centre", "accessibilityspeechpitch", "switch-control"]
        for slug in targets + ["apple"] {
            let folder = tags.appendingPathComponent(slug)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try Data("live".utf8).write(to: folder.appendingPathComponent("index.html"))
        }

        // A missing series index must stop publication, not install a broken redirect.
        XCTAssertThrowsError(try Days365TagRedirects.publish(in: build))
        try Data("series".utf8).write(to: series.appendingPathComponent("index.html"))
        try Days365TagRedirects.publish(in: build)

        func page(_ path: String) throws -> String {
            try String(contentsOf: tags.appendingPathComponent("\(path)/index.html"), encoding: .utf8)
        }
        XCTAssertEqual(try page("apple"), "live")
        for path in ["ios/page-15", "accessibility/page-4", "a11y"] {
            XCTAssertTrue(try page(path).contains(#"content="0;url=/365-days-ios-accessibility/""#))
        }
        XCTAssertTrue(try page("accessibilityelement/page-2").contains("0;url=/365-days-ios-accessibility/tag/accessibilityelement/"))
        let alias = try page("switch")
        XCTAssertTrue(alias.contains(#"href="/365-days-ios-accessibility/tag/switch-control/""#))
        XCTAssertTrue(alias.contains(#"rel="canonical" href="https://accessibilityupto11.com/365-days-ios-accessibility/tag/switch-control/""#))
    }

    @MainActor
    func testFirstPublishAndReplacementRemoveStalePagesOnlyOnSuccess() async throws {
        let project = try temporaryBuild()
        let live = project.appendingPathComponent("Build")
        let home = live.appendingPathComponent("index.html")
        let stale = live.appendingPathComponent("retired.html")
        let assets = project.appendingPathComponent("Assets")
        try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: false)
        let source = assets.appendingPathComponent("marker")
        try Data("source".utf8).write(to: source)

        try await BuildOutput.publish(in: project) { staging in
            try Data("first".utf8).write(to: staging.appendingPathComponent("index.html"))
            try Data("old".utf8).write(to: staging.appendingPathComponent("retired.html"))
            XCTAssertFalse(FileManager.default.fileExists(atPath: live.path))
        }
        try await BuildOutput.publish(in: project) { staging in
            try Data("second".utf8).write(to: staging.appendingPathComponent("index.html"))
            XCTAssertEqual(try String(contentsOf: home, encoding: .utf8), "first")
            XCTAssertTrue(FileManager.default.fileExists(atPath: stale.path))
        }

        XCTAssertEqual(try String(contentsOf: home, encoding: .utf8), "second")
        XCTAssertFalse(FileManager.default.fileExists(atPath: stale.path))
        XCTAssertEqual(try String(contentsOf: source, encoding: .utf8), "source")
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: project.appendingPathComponent(".build").path).isEmpty)
    }

    @MainActor
    func testLateValidationFailureKeepsLastSuccessfulBuild() async throws {
        enum Failure: Error { case validation }
        let project = try temporaryBuild()
        let live = project.appendingPathComponent("Build")
        try FileManager.default.createDirectory(at: live, withIntermediateDirectories: false)
        let home = live.appendingPathComponent("index.html")
        try Data("working".utf8).write(to: home)

        do {
            try await BuildOutput.publish(in: project) { staging in
                try Data("rejected".utf8).write(to: staging.appendingPathComponent("index.html"))
                try UniversalLinkConfiguration.publishAASA(in: staging)
                throw Failure.validation
            }
            XCTFail("Expected validation failure")
        } catch Failure.validation {}

        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: live.path), ["index.html"])
        XCTAssertEqual(try String(contentsOf: home, encoding: .utf8), "working")
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: project.appendingPathComponent(".build").path).isEmpty)
    }

    @MainActor
    func testInstallFailurePreservesUnexpectedFileAtDestination() async throws {
        let project = try temporaryBuild()
        let destination = project.appendingPathComponent("Build")
        try Data("keep".utf8).write(to: destination)
        do {
            try await BuildOutput.publish(in: project) { staging in
                try Data("generated".utf8).write(to: staging.appendingPathComponent("index.html"))
            }
            XCTFail("Expected a directory installation error")
        } catch {
            XCTAssertEqual((error as NSError).domain, NSPOSIXErrorDomain)
        }
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), "keep")
    }

    func testSitemapTagsComeFromTheStagedSite() throws {
        let staging = try temporaryBuild()
        try FileManager.default.createDirectory(at: staging.appendingPathComponent("tags/new-tag"), withIntermediateDirectories: true)
        XCTAssertEqual(BlogSitemapEntry.blogTagPaths(in: staging), ["/tags", "/tags/new-tag"])
    }

    func testEveryFeedMustExistAndParse() throws {
        let directory = try temporaryBuild()
        let feeds = ["feed.rss", "365-days-feed.rss", "off-topic-feed.rss"].map {
            directory.appendingPathComponent($0)
        }
        let valid = Data("<rss version=\"2.0\"><channel><title>A &amp; B</title></channel></rss>".utf8)
        for feed in feeds { try valid.write(to: feed) }
        try RSSPublisher.validateFeeds(in: directory)

        for feed in feeds {
            try FileManager.default.removeItem(at: feed)
            XCTAssertThrowsError(try RSSPublisher.validateFeeds(in: directory))
            try Data("<rss><channel></rss>".utf8).write(to: feed)
            XCTAssertThrowsError(try RSSPublisher.validateFeeds(in: directory))
            try valid.write(to: feed)
        }
    }

    func testStylesheetVersionsTrackChangesIndependentlyAndPreserveFeedLinks() throws {
        let directory = try temporaryBuild()
        try FileManager.default.createDirectory(at: directory.appendingPathComponent("css"), withIntermediateDirectories: true)
        let core = "/css/ignite-core.min.css"
        let custom = "/custom-navigation.css"
        let coreFile = directory.appendingPathComponent(core)
        try Data("body {}".utf8).write(to: coreFile)
        try Data(".card {}".utf8).write(to: directory.appendingPathComponent(custom))

        let initial = try StylesheetPublisher.publish(in: directory)
        XCTAssertEqual(try StylesheetPublisher.publish(in: directory), initial)
        try Data("body { color: red }".utf8).write(to: coreFile)
        let changed = try StylesheetPublisher.publish(in: directory)
        XCTAssertNotEqual(initial[core], changed[core])
        XCTAssertEqual(initial[custom], changed[custom])

        let html = #"<link href="/custom-navigation.css"><link href="/css/ignite-core.min.css"><link href="/365-days-feed.rss">"#
        let output = CanonicalURLPublisher.rewrite(html: html, buildDirectory: directory, stylesheetLinks: changed)
        XCTAssertTrue(output.contains(try XCTUnwrap(changed[custom])))
        XCTAssertTrue(output.contains(try XCTUnwrap(changed[core])))
        XCTAssertTrue(output.contains(#"href="/365-days-feed.rss""#))
    }
}
