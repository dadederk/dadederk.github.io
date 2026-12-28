import Foundation
import Ignite

enum SitemapPublisher {
    static func publish(in buildDirectory: URL) throws {
        try generateEnhancedSitemap(in: buildDirectory)
        try generateImageSitemap(in: buildDirectory)
    }

    /// Generate a sitemap whose URLs match the final served URLs and whose
    /// lastmod values come from content dates rather than build time.
    private static func generateEnhancedSitemap(in buildDirectory: URL) throws {
        BuildLogger.step(.sitemap, "generating enhanced sitemap")

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        let blogPosts = BlogSitemapEntry.loadAll()
        let days365Posts = Days365Loader.loadPosts()
        let offTopicPosts = OffTopicLoader.loadPosts()
        let latestBlogDate = blogPosts.map(\.lastModifiedDate).max()
        let latestDaysDate = days365Posts.map { $0.modifiedDate ?? $0.date }.max()
        let latestOffTopicDate = offTopicPosts.map { $0.modifiedDate ?? $0.date }.max()
        let latestSiteDate = (
            blogPosts.map(\.lastModifiedDate)
                + days365Posts.map { $0.modifiedDate ?? $0.date }
                + offTopicPosts.map { $0.modifiedDate ?? $0.date }
        ).max()

        var sitemap = """
        <?xml version="1.0" encoding="UTF-8"?>
        <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
        """

        var totalURLs = 0
        func appendURL(path: String, lastModified: Date? = nil) {
            totalURLs += 1
            sitemap += """
            <url>
                <loc>\(SiteMeta.absolutePageURL(for: path))</loc>
            """
            if let lastModified {
                sitemap += "\n        <lastmod>\(dateFormatter.string(from: lastModified))</lastmod>"
            }
            sitemap += "\n    </url>"
        }

        let mainPages: [(String, Date?)] = [
            ("/", latestSiteDate),
            ("/blog", latestBlogDate),
            ("/about", nil),
            ("/about/publications", nil),
            ("/about/talks", nil),
            ("/about/podcasts", nil),
            ("/resources", nil),
            (SiteMeta.contentLicensePath, nil),
            ("/apps", nil),
            ("/365-days-ios-accessibility", latestDaysDate),
            ("/off-topic", latestOffTopicDate),
        ]

        for (path, lastModified) in mainPages {
            appendURL(path: path, lastModified: lastModified)
        }

        // Add app pages
        let appPages = AppsData.loadContent().apps.flatMap { app in
            [
                "/apps/\(app.slug)",
                "/apps/\(app.slug)/terms",
                "/apps/\(app.slug)/privacy",
            ]
        }

        let pressPages = AppsData.loadContent().apps
            .filter { AppPressKits.appSlugs.contains($0.slug) }
            .map { "/apps/\($0.slug)/press" }

        for path in appPages + pressPages {
            appendURL(path: path)
        }

        // Add long-form blog posts from Content/post (Ignite articles aren't available here).
        BuildLogger.detail("Adding \(blogPosts.count) blog post URLs")
        for post in blogPosts {
            appendURL(path: post.path, lastModified: post.lastModifiedDate)
        }

        // Add Ignite blog tag index pages generated under Build/tags.
        let blogTagPaths = BlogSitemapEntry.blogTagPaths(in: buildDirectory).filter(ArchiveIndexing.shouldIndex)
        BuildLogger.detail("Adding \(blogTagPaths.count) blog tag URLs")
        for tagPath in blogTagPaths {
            let slug = String(tagPath.dropFirst("/tags/".count))
            let matchingDates = tagPath == "/tags"
                ? blogPosts.map(\.lastModifiedDate)
                : blogPosts
                    .filter { post in post.tags.contains { $0.convertedToSlug() == slug } }
                    .map(\.lastModifiedDate)
            appendURL(path: tagPath, lastModified: matchingDates.max())
        }

        // Add 365 Days posts
        BuildLogger.detail("Adding \(days365Posts.count) 365 Days post URLs")
        for post in days365Posts {
            appendURL(path: post.path, lastModified: post.modifiedDate ?? post.date)
        }

        BuildLogger.detail("Adding \(offTopicPosts.count) Off Topic post URLs")
        for post in offTopicPosts {
            appendURL(path: post.path, lastModified: post.modifiedDate ?? post.date)
        }

        // Pagination page 2+ are noindex and omitted from the sitemap; page 1 hub stays indexed.

        // Add tag pages (page 1 only; pagination is noindex)
        let allTags = Days365Loader.allTags()
        var tagPageCount = 0
        BuildLogger.detail("Adding 365 Days tag URLs")
        for tag in allTags {
            let tagSlug = Days365Loader.tagSlug(for: tag)
            let baseTagPath = "/365-days-ios-accessibility/tag/\(tagSlug)"
            guard ArchiveIndexing.shouldIndex(path: baseTagPath) else { continue }
            let tagDate = Days365Loader.posts(withTag: tag)
                .map { $0.modifiedDate ?? $0.date }
                .max()
            appendURL(path: baseTagPath, lastModified: tagDate)
            tagPageCount += 1
        }
        BuildLogger.detail("Added \(tagPageCount) 365 Days tag URLs")

        sitemap += "\n</urlset>"

        // Write enhanced sitemap
        let sitemapFile = buildDirectory.appendingPathComponent("sitemap.xml")

        try sitemap.write(to: sitemapFile, atomically: true, encoding: .utf8)
        BuildLogger.success(.sitemap, "generated enhanced sitemap with \(totalURLs) URLs")
    }

    /// Generate image sitemap for better image SEO
    private static func generateImageSitemap(in buildDirectory: URL) throws {
        BuildLogger.step(.imageSitemap, "generating image sitemap")

        var imageSitemap = """
        <?xml version="1.0" encoding="UTF-8"?>
        <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
                xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">
        """

        // Add images from long-form blog posts
        let blogPosts = BlogSitemapEntry.loadAll()
        let blogImageCount = blogPosts.compactMap(\.image).count
        BuildLogger.detail("Adding \(blogImageCount) images from blog posts")
        for post in blogPosts {
            guard let imagePath = post.image else { continue }
            let imageURL = "https://accessibilityupto11.com\(imagePath)"

            imageSitemap += """
            <url>
                <loc>\(SiteMeta.absolutePageURL(for: post.path))</loc>
                <image:image>
                    <image:loc>\(imageURL)</image:loc>
                    <image:title>\(XMLText.escape(post.title))</image:title>
                    <image:caption>\(XMLText.escape(post.title))</image:caption>
                </image:image>
            </url>
            """
        }

        // Add images from 365 Days posts
        let days365Posts = Days365Loader.loadPosts()
        let days365ImageCount = days365Posts.compactMap { $0.image }.count
        BuildLogger.detail("Adding \(days365ImageCount) images from 365 Days posts")
        for post in days365Posts {
            if let imagePath = post.image {
                let imageTitle = post.topicTitle
                let imageCaption = post.excerpt
                let imageURL = "https://accessibilityupto11.com\(imagePath)"

                imageSitemap += """
                <url>
                    <loc>\(SiteMeta.absolutePageURL(for: post.path))</loc>
                    <image:image>
                        <image:loc>\(imageURL)</image:loc>
                        <image:title>\(XMLText.escape(imageTitle))</image:title>
                        <image:caption>\(XMLText.escape(imageCaption))</image:caption>
                    </image:image>
                </url>
                """
            }
        }

        // Add site logo and branding images
        let siteImages = [
            ("/Images/Site/Global/LogoShare.png", "Accessibility up to 11! Logo", "iOS accessibility development blog logo"),
            ("/Images/Site/Global/Logo.png", "Accessibility up to 11! Logo", "iOS accessibility development blog logo"),
            ("/Images/Site/Global/Logo-dark.png", "Accessibility up to 11! Logo - Dark Mode", "iOS accessibility development blog logo for dark mode"),
            ("/Images/Site/Global/LogoDarkMode.png", "Accessibility up to 11! Logo - Dark Mode", "iOS accessibility development blog logo for dark mode")
        ]
        BuildLogger.detail("Adding \(siteImages.count) site branding images")

        for (imagePath, title, caption) in siteImages {
            let imageURL = "https://accessibilityupto11.com\(imagePath)"
            imageSitemap += """
            <url>
                <loc>https://accessibilityupto11.com/</loc>
                <image:image>
                    <image:loc>\(imageURL)</image:loc>
                    <image:title>\(XMLText.escape(title))</image:title>
                    <image:caption>\(XMLText.escape(caption))</image:caption>
                </image:image>
            </url>
            """
        }

        imageSitemap += """
        </urlset>
        """

        // Write image sitemap
        let imageSitemapFile = buildDirectory.appendingPathComponent("image-sitemap.xml")

        try imageSitemap.write(to: imageSitemapFile, atomically: true, encoding: .utf8)
        let imageCount = blogImageCount + days365ImageCount + siteImages.count
        BuildLogger.success(.imageSitemap, "generated image sitemap with \(imageCount) images")
    }
}
