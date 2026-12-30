import XCTest
@testable import AccessibilityUpTo11

final class ResourceTests: XCTestCase {
    func testCardsKeepPrimaryLinkSeparateFromCreditsAndDetails() throws {
        let sections = try ResourcesMarkdownLoader.parse("""
        # Apple
        ## Podcast
        * ![](/show.jpg) [Episode 1](https://show.test/1?a=b&c=d) [Show](https://show.test)
          With [Guest](https://guest.test)
          on iOS.
        * [Episode 2](https://show.test/2)
        # Android
        * [Blog](https://blog.test)
        """).sections

        XCTAssertEqual(sections.map(\.title), ["Apple", "Android"])
        let groups = sections.flatMap(\.subsections)
        XCTAssertEqual(groups.map(\.title), ["Podcast", "Resources"])
        XCTAssertEqual(groups.map { $0.items.count }, [2, 1])
        let first = try XCTUnwrap(groups.first?.items.first)
        XCTAssertEqual(first.title, "Episode 1")
        XCTAssertEqual(first.url, "https://show.test/1?a=b&c=d")
        XCTAssertEqual(first.imagePath, "/show.jpg")
        XCTAssertEqual(first.credit, "[Show](https://show.test)")
        XCTAssertEqual(first.detail, "With [Guest](https://guest.test) on iOS.")
        XCTAssertNil(groups.first?.items.last?.imagePath)
    }

    func testSubsectionsStayUnderTheirOwnPlatform() throws {
        let sections = try ResourcesMarkdownLoader.parse("""
        # Apple Platforms
        ## Books
        * [First](https://first.test)
        ## Podcast Episodes
        * [Second](https://second.test)
        # Accessibility
        ## Books
        * [Third](https://third.test)
        """).sections

        XCTAssertEqual(sections.map { $0.subsections.map(\.title) }, [["Books", "Podcast Episodes"], ["Books"]])
        XCTAssertEqual(sections.flatMap(\.subsections).map { $0.items.map(\.title) }, [["First"], ["Second"], ["Third"]])
    }

    func testEveryPublishedBulletHasAResourceAndLocalArtwork() throws {
        let content = try String(contentsOfFile: "Resources/resources.md", encoding: .utf8)
        let items = ResourcesMarkdownLoader.resources.value.sections.flatMap(\.subsections).flatMap(\.items)
        XCTAssertFalse(items.isEmpty)
        XCTAssertEqual(items.count, content.split(separator: "\n").filter { $0.hasPrefix("* ") }.count)
        for item in items {
            XCTAssertEqual(URL(string: item.url)?.scheme, "https", item.title)
            let path = try XCTUnwrap(item.imagePath, item.title)
            XCTAssertTrue(FileManager.default.fileExists(atPath: "Assets" + path), path)
        }
    }
}
