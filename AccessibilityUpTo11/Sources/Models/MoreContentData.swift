import Foundation
import Ignite

// MARK: - Data Aggregator for More Content

struct MoreContentData {
    let publications: [PublicationItem]
    let talks: [TalkItem]
    let podcasts: [PodcastItem]
    
    /// Cards shown in each About section. The rest live on the category page.
    static let aboutSectionLimit = 3

    static func loadContent() -> MoreContentData {
        return MarkdownContentLoader.loadMoreContent()
    }
    
    // Helper struct for parsing markdown content
    struct ContentItem {
        enum Kind: String { case publication, talk, podcast }

        let type: Kind
        let title: String
        let subtitle: String?
        let description: String
        let preview: String?
        let publisher: String?
        let imagePath: String?
        let imageDescription: String?
        let actions: [ActionItem]
        let date: Date
        let appendToArchive: Bool

        // Backfilled appearances should keep their dates without displacing featured work.
        static func displayOrder(_ lhs: Self, _ rhs: Self) -> Bool {
            if lhs.appendToArchive != rhs.appendToArchive { return !lhs.appendToArchive }
            if lhs.date != rhs.date { return lhs.date > rhs.date }
            return lhs.title < rhs.title
        }
    }
}
