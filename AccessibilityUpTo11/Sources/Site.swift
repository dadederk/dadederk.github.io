import Foundation
import Ignite

@main
struct AccessibilityUpTo11Website {
    static func main() async {
        let projectDirectory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        do {
            try ImageOptimizationPublisher.preflight()
            try await BuildOutput.publish(in: projectDirectory) { buildDirectory in
                var site = AccessibilityUpTo11Site()
                BuildLogger.step(.build, "publishing Ignite site")
                try await site.publish(sourceDirectory: projectDirectory, buildDirectory: buildDirectory)
                BuildLogger.success(.build, "Ignite pages generated")

                // Generate responsive image derivatives and rewrite image markup before
                // the remaining publishers validate or deploy the generated HTML.
                try ImageOptimizationPublisher.publish(in: buildDirectory)

                // Ignite's nav current state is an exact path match. Mark Apps on child pages.
                try NavigationSectionMarker.markBuiltSite(at: buildDirectory)

                try RSSPublisher.publish(in: buildDirectory)
                try SitemapPublisher.publish(in: buildDirectory)

                // Agent discovery artifacts (llms-full, content-index, markdown mirrors)
                try AgentDiscoveryPublisher.publish(in: buildDirectory)

                // Ignite regenerates a minimal robots.txt; replace it with the curated Assets copy.
                try publishRobotsTxt(in: buildDirectory)

                // Generate AASA file from the universal-link route configuration.
                try publishUniversalLinksAssociationFile(in: buildDirectory)

                // Match GitHub Pages' final trailing-slash URLs throughout HTML.
                let stylesheetLinks = try StylesheetPublisher.publish(in: buildDirectory)
                try CanonicalURLPublisher.publish(buildDirectory: buildDirectory, stylesheetLinks: stylesheetLinks)

                // Validate generated social metadata.
                try runSocialMetaValidation(in: buildDirectory)
            }
            BuildLogger.success(.build, "installed generated site in Build")
        } catch {
            BuildLogger.failure(.build, error.localizedDescription)
            exit(EXIT_FAILURE)
        }
    }
    
    /// Copy the curated robots.txt from Assets, replacing Ignite's generated file.
    static func publishRobotsTxt(in buildDirectory: URL) throws {
        BuildLogger.step(.sitemap, "publishing curated robots.txt")
        let fileManager = FileManager.default
        let currentDirectory = URL(fileURLWithPath: fileManager.currentDirectoryPath)
        let source = currentDirectory.appendingPathComponent("Assets/robots.txt")
        let destination = buildDirectory.appendingPathComponent("robots.txt")

        guard fileManager.fileExists(atPath: source.path) else {
            throw NSError(
                domain: "AccessibilityUpTo11Website",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Missing Assets/robots.txt at \(source.path)"]
            )
        }

        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.copyItem(at: source, to: destination)
        BuildLogger.success(.sitemap, "published curated robots.txt")
    }

    /// Run social metadata checks against generated HTML.
    static func runSocialMetaValidation(in buildDirectory: URL) throws {
        if ProcessInfo.processInfo.environment["SKIP_SOCIAL_META_CHECK"] == "1" {
            BuildLogger.warning(.socialMetadata, "skipping validation because SKIP_SOCIAL_META_CHECK=1")
            return
        }

        BuildLogger.step(.socialMetadata, "validating generated pages")
        let process = Process()
        process.currentDirectoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["swift", "Scripts/CheckSocialMeta.swift", "--no-build"]

        var environment = ProcessInfo.processInfo.environment
        environment["SWIFTPM_MODULECACHE_OVERRIDE"] = "/tmp/swiftpm-module-cache"
        environment["CLANG_MODULE_CACHE_PATH"] = "/tmp/clang-module-cache"
        environment["SOCIAL_META_PROJECT_DIR"] = process.currentDirectoryURL?.path
        environment["SOCIAL_META_BUILD_DIR"] = buildDirectory.path
        process.environment = environment

        try process.run()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            throw NSError(
                domain: "AccessibilityUpTo11Website",
                code: Int(process.terminationStatus),
                userInfo: [
                    NSLocalizedDescriptionKey: "Social metadata validation failed with status \(process.terminationStatus)."
                ]
            )
        }

        BuildLogger.success(.socialMetadata, "validation completed")
    }

    static func publishUniversalLinksAssociationFile(in buildDirectory: URL) throws {
        BuildLogger.step(.universalLinks, "publishing apple-app-site-association")
        try UniversalLinkConfiguration.publishAASA(in: buildDirectory)
        BuildLogger.success(.universalLinks, "published apple-app-site-association")
    }
}

struct AccessibilityUpTo11Site: Site {    
    var name = "Accessibility up to 11!"
    var titleSuffix = " • Accessibility up to 11!"
    var url = URL(static: "https://accessibilityupto11.com")
    var builtInIconsEnabled = true
    var description = "iOS accessibility development blog and resources for developers who want to make their apps accessible to everyone."
    
    var author = "Dani Devesa Derksen-Staats"
    var language = Language.english
    var timeZone = TimeZone.current
    
    var homePage = Home()
    var layout = MainLayout()
    var tagPage = MyTagPage()
    
    // Disable HTML prettifying to fix code block issues
    var prettifyHTML = false
    
    // Custom themes for old paper aesthetic
    var lightTheme: (any Theme)? = AccessibilityUpTo11Theme()
    var darkTheme: (any Theme)? = AccessibilityUpTo11DarkTheme()
    
    // Enable RSS feed for the blog with user's specified configuration
    var feedConfiguration = FeedConfiguration(
        mode: .full,
        contentCount: 1000,
        path: "/feed.rss",
        image: FeedConfiguration.FeedImage(
            url: "https://accessibilityupto11.com/Images/Site/Global/LogoShare.png",
            width: 144,
            height: 144
        )
    )
    
    // Enable syntax highlighting for code blocks
    var syntaxHighlighterConfiguration: SyntaxHighlighterConfiguration {
        .init(
            languages: [.swift, .objectiveC, .bash],
            lineNumberVisibility: .hidden,
            firstLineNumber: 1,
            shouldWrapLines: false
        )
    }
    
    // Custom article layout for blog posts
    var articlePages: [any ArticlePage] {
        BlogPostLayout()
    }
    
    // Static pages
    var staticPages: [any StaticPage] {
        var pages: [any StaticPage] = [
            Blog(),
            // Days365(), // Removed - now handled by Days365StaticPages.generateAllPages()
            About(),
            PublicationsPage(),
            TalksPage(),
            PodcastsPage(),
            Resources(),
            ContentLicense(),
            Apps()
        ]

        let visibleApps = AppsData.loadContent().apps
        let visibleAppSlugs = Set(visibleApps.map(\.slug))

        for app in visibleApps {
            pages.append(UniversalAppPage(appIdentifier: app.slug, pageType: .main))
            pages.append(UniversalAppPage(appIdentifier: app.slug, pageType: .terms))
            pages.append(UniversalAppPage(appIdentifier: app.slug, pageType: .privacy))
            if AppPressKits.appSlugs.contains(app.slug) {
                pages.append(UniversalAppPage(appIdentifier: app.slug, pageType: .press))
            }
        }

        for slug in UniversalLinkConfiguration.openPageSlugs where visibleAppSlugs.contains(slug) {
            pages.append(UniversalAppPage(appIdentifier: slug, pageType: .open))
        }
        
        // Add all 365 days posts and tag pages
        pages.append(contentsOf: Days365StaticPages.generateAllPages())

        pages.append(contentsOf: OffTopicStaticPages.generateAllPages())
        
        return pages
    }
    
}
