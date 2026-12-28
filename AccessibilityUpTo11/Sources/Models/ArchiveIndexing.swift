import Foundation
import Ignite

/// Keep archive filters available to readers even when they add no distinct search result.
enum ArchiveIndexing {
    static func shouldIndex(path: String) -> Bool {
        let path = "/" + path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if path.contains("/page-") || path.hasSuffix("/open") || path == "/tags" {
            return false
        }
        if path.hasPrefix("/tags/") {
            return blogPaths.contains(path)
        }
        if path.hasPrefix("/365-days-ios-accessibility/tag/") {
            return tipPaths.contains(path)
        }
        return true
    }

    /// The blog listing already contains the full collection.
    private static let blogPaths: Set<String> = {
        let posts = BlogSitemapEntry.loadAll()
        var counts: [String: Int] = [:]
        for post in posts {
            for slug in Set(post.tags.map { $0.convertedToSlug() }) {
                counts["/tags/" + slug, default: 0] += 1
            }
        }
        return Set(counts.filter { $0.value > 1 && $0.value < posts.count }.keys)
    }()

    private static let tipPaths: Set<String> = Set(Days365Loader.allTags().compactMap { tag in
        guard Days365Loader.posts(withTag: tag).count > 1 else { return nil }
        return "/365-days-ios-accessibility/tag/" + Days365Loader.tagSlug(for: tag)
    })
}
