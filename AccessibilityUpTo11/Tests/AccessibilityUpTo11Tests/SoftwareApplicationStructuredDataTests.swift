import Foundation
import Testing
@testable import AccessibilityUpTo11

struct SoftwareApplicationStructuredDataTests {
    @Test func xarraKeepsListeningSurfacesOutOfOperatingSystemMetadata() throws {
        struct Metadata: Decodable {
            let operatingSystem: String
        }

        let apps = AppsJSONLoader.loadAppsContent(environment: [:]).apps
        let xarra = try #require(apps.first { $0.slug == "xarra" })
        let json = SoftwareApplicationStructuredData.json(for: xarra)
        let metadata = try JSONDecoder().decode(Metadata.self, from: Data(json.utf8))

        #expect(xarra.platforms.contains("CarPlay"))
        #expect(xarra.platforms.contains("Apple HomeView"))
        #expect(metadata.operatingSystem == "iOS, iPadOS, macOS, visionOS")
    }
}
