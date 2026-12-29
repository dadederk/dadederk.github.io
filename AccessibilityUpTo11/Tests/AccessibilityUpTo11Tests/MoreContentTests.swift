import XCTest
@testable import AccessibilityUpTo11

final class MoreContentTests: XCTestCase {
    func testBackfilledItemsFollowFeaturedWorkAcrossCollections() throws {
        let items = MarkdownContentLoader.loadAllContentItems()
        let split = try XCTUnwrap(items.firstIndex(where: \.appendToArchive))
        XCTAssertGreaterThanOrEqual(split, MoreContentData.aboutSectionLimit)
        XCTAssertTrue(items[split...].allSatisfy(\.appendToArchive))
        for group in [items[..<split], items[split...]] {
            let dates = group.map(\.date)
            XCTAssertEqual(dates, dates.sorted(by: >))
        }
    }

    func testArchiveOrderAndMedia() throws {
        let content = MoreContentData.loadContent()
        let limit = MoreContentData.aboutSectionLimit
        let publications = content.publications.dropFirst(limit).map(\.title)
        let talks = content.talks.dropFirst(limit).map(\.subtitle)
        let interviews = content.podcasts.dropFirst(limit).map(\.title)
        XCTAssertTrue(publications.contains("Appt Mobile Accessibility News"))
        XCTAssertTrue(talks.contains("axe-con 2024"))
        XCTAssertTrue(talks.contains("Interactius · Spanish"))
        for title in ["Zero to Accessible", "Apple Coding", "CodeNewbie", "Territorimac"] {
            XCTAssertTrue(interviews.contains(title), title)
        }

        for item in MarkdownContentLoader.loadAllContentItems() where item.appendToArchive {
            let path = try XCTUnwrap(item.imagePath)
            XCTAssertTrue(FileManager.default.fileExists(atPath: "Assets" + path), path)
            let actions = try XCTUnwrap(item.actions)
            XCTAssertFalse(actions.isEmpty)
            for action in actions {
                let target = try XCTUnwrap(action["target"])
                XCTAssertEqual(URL(string: target)?.scheme, "https", target)
            }
        }
    }
}
