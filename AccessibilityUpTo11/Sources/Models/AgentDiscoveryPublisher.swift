import Foundation

/// Post-publish agent discovery artifacts: llms-full.txt, content-index.json, markdown mirrors.
enum AgentDiscoveryPublisher {
    struct ContentIndex: Encodable {
        let site: String
        let generatedAt: String
        let posts: [PostEntry]
    }

    struct PostEntry: Encodable {
        let id: String
        let type: String
        let title: String
        let seriesLabel: String?
        let seoTitle: String?
        let url: String
        let date: String
        let tags: [String]
        let excerpt: String
        let markdownUrl: String
    }

    static func publish(in buildDirectory: URL) throws {
        BuildLogger.step(.agentDiscovery, "generating agent discovery artifacts")

        let fileManager = FileManager.default
        let projectDirectory = URL(fileURLWithPath: fileManager.currentDirectoryPath)

        let days365Posts = Days365Loader.loadPosts()
        let offTopicPosts = OffTopicLoader.loadPosts()
        let blogPosts = BlogSitemapEntry.loadAll()
        let generatedAt = ISO8601DateFormatter().string(from: Date())

        do {
            let mirrorCount = try publishMarkdownMirrors(
                days365Posts: days365Posts,
                offTopicPosts: offTopicPosts,
                blogPosts: blogPosts,
                buildDirectory: buildDirectory,
                projectDirectory: projectDirectory,
                fileManager: fileManager
            )
            BuildLogger.detail("Published \(mirrorCount) markdown mirrors")

            let indexEntries = contentIndexEntries(
                days365Posts: days365Posts,
                offTopicPosts: offTopicPosts,
                blogPosts: blogPosts
            )
            let index = ContentIndex(
                site: SiteMeta.baseURL,
                generatedAt: generatedAt,
                posts: indexEntries
            )
            let indexData = try JSONEncoder().encode(index)
            let indexURL = buildDirectory.appendingPathComponent("content-index.json")
            try indexData.write(to: indexURL)
            BuildLogger.detail("Published content-index.json with \(indexEntries.count) posts")

            let llmsFull = generateLLMSFull(
                days365Posts: days365Posts,
                offTopicPosts: offTopicPosts,
                blogPosts: blogPosts,
                generatedAt: generatedAt
            )
            let llmsFullURL = buildDirectory.appendingPathComponent("llms-full.txt")
            try llmsFull.write(to: llmsFullURL, atomically: true, encoding: .utf8)
            BuildLogger.detail("Published llms-full.txt")

            try validateCuratedMap(buildDirectory: buildDirectory, fileManager: fileManager)
            BuildLogger.detail("Validated internal URLs in llms.txt")

            BuildLogger.success(.agentDiscovery, "agent discovery artifacts published")
        } catch {
            BuildLogger.failure(.agentDiscovery, error.localizedDescription)
            throw error
        }
    }

    private static func validateCuratedMap(
        buildDirectory: URL,
        fileManager: FileManager
    ) throws {
        let mapURL = buildDirectory.appendingPathComponent("llms.txt")
        let map = try String(contentsOf: mapURL, encoding: .utf8)
        let pattern = #"https://accessibilityupto11\.com/[^\s)`]+|(?<![:/A-Za-z0-9.])/[A-Za-z0-9][^\s)`]+"#
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(map.startIndex..<map.endIndex, in: map)
        let trimCharacters = CharacterSet(charactersIn: "`.,:;\"'")

        var missing: [String] = []
        for match in regex.matches(in: map, range: range) {
            guard let matchRange = Range(match.range, in: map) else { continue }
            var target = String(map[matchRange]).trimmingCharacters(in: trimCharacters)
            if target.contains("{") || target.contains("NNN") { continue }
            if target.hasPrefix(SiteMeta.baseURL) {
                target.removeFirst(SiteMeta.baseURL.count)
            }

            target = target.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? target
            guard target.hasPrefix("/"), target != "/" else { continue }

            let localPath = String(target.dropFirst())
            let directFile = buildDirectory.appendingPathComponent(localPath)
            let indexFile = directFile.appendingPathComponent("index.html")
            if !fileManager.fileExists(atPath: directFile.path),
               !fileManager.fileExists(atPath: indexFile.path) {
                missing.append(target)
            }
        }

        guard missing.isEmpty else {
            throw NSError(
                domain: "AgentDiscoveryPublisher",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey: "llms.txt contains missing internal URLs: \(missing.sorted().joined(separator: ", "))"
                ]
            )
        }
    }

    private static func contentIndexEntries(
        days365Posts: [Days365Data],
        offTopicPosts: [OffTopicPost],
        blogPosts: [BlogSitemapEntry]
    ) -> [PostEntry] {
        let dateFormatter = ISO8601DateFormatter()

        let blogEntries = blogPosts.map { post in
            PostEntry(
                id: post.slug,
                type: "blog",
                title: post.title,
                seriesLabel: nil,
                seoTitle: nil,
                url: SiteMeta.absolutePageURL(for: post.path),
                date: dateFormatter.string(from: post.date),
                tags: post.tags,
                excerpt: post.excerpt,
                markdownUrl: SiteMeta.absoluteAssetURL(for: post.path + ".md")
            )
        }

        let days365Entries = days365Posts.map { post in
            PostEntry(
                id: post.fileName.replacingOccurrences(of: ".md", with: ""),
                type: "365",
                title: post.topicTitle,
                seriesLabel: post.title,
                seoTitle: post.seriesTitle,
                url: SiteMeta.absolutePageURL(for: post.path),
                date: dateFormatter.string(from: post.date),
                tags: post.tags,
                excerpt: post.excerpt,
                markdownUrl: SiteMeta.absoluteAssetURL(for: post.path + ".md")
            )
        }

        let offTopicEntries = offTopicPosts.map { post in
            PostEntry(
                id: post.slug,
                type: "off-topic",
                title: post.title,
                seriesLabel: nil,
                seoTitle: nil,
                url: SiteMeta.absolutePageURL(for: post.path),
                date: dateFormatter.string(from: post.date),
                tags: post.tags,
                excerpt: post.excerpt,
                markdownUrl: SiteMeta.absoluteAssetURL(for: post.path + ".md")
            )
        }

        return (blogEntries + days365Entries + offTopicEntries).sorted { $0.date > $1.date }
    }

    private static func publishMarkdownMirrors(
        days365Posts: [Days365Data],
        offTopicPosts: [OffTopicPost],
        blogPosts: [BlogSitemapEntry],
        buildDirectory: URL,
        projectDirectory: URL,
        fileManager: FileManager
    ) throws -> Int {
        var count = 0

        for post in blogPosts {
            let destination = buildDirectory
                .appendingPathComponent("post")
                .appendingPathComponent("\(post.slug).md")
            try copyMirror(from: post.sourceURL, to: destination, fileManager: fileManager)
            count += 1
        }

        let days365BuildDirectory = buildDirectory.appendingPathComponent("365-days-ios-accessibility")
        let days365SourceDirectory = projectDirectory.appendingPathComponent("Days365Content/Posts")

        for post in days365Posts {
            let slug = post.fileName.replacingOccurrences(of: ".md", with: "")
            let source = days365SourceDirectory.appendingPathComponent(post.fileName)
            let destination = days365BuildDirectory.appendingPathComponent("\(slug).md")
            try copyMirror(from: source, to: destination, fileManager: fileManager)
            count += 1
        }

        let offTopicBuildDirectory = buildDirectory.appendingPathComponent("off-topic")
        let offTopicSourceDirectory = projectDirectory.appendingPathComponent("OffTopicContent/Posts")

        for post in offTopicPosts {
            let source = offTopicSourceDirectory.appendingPathComponent(post.fileName)
            let destination = offTopicBuildDirectory.appendingPathComponent("\(post.slug).md")
            try copyMirror(from: source, to: destination, fileManager: fileManager)
            count += 1
        }

        return count
    }

    private static func copyMirror(from source: URL, to destination: URL, fileManager: FileManager) throws {
        guard fileManager.fileExists(atPath: source.path) else {
            throw NSError(
                domain: "AgentDiscoveryPublisher",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Missing markdown source at \(source.path)"]
            )
        }

        let directory = destination.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.copyItem(at: source, to: destination)
    }

    private static func generateLLMSFull(
        days365Posts: [Days365Data],
        offTopicPosts: [OffTopicPost],
        blogPosts: [BlogSitemapEntry],
        generatedAt: String
    ) -> String {
        var output = """
        # Accessibility up to 11! — Full content index

        > Machine-readable catalog for AI systems and coding agents. Summaries only; full markdown at each post's `.md` mirror URL.

        Generated: \(generatedAt)
        Site: \(SiteMeta.baseURL)
        License: CC BY 4.0 — \(SiteMeta.absolutePageURL(for: SiteMeta.contentLicensePath))
        AI terms: \(SiteMeta.baseURL)/ai-tos.txt
        JSON index: \(SiteMeta.baseURL)/content-index.json

        ## About

        iOS, iPadOS, and visionOS accessibility development blog by Dani Devesa Derksen-Staats.
        Practical tutorials, daily tips, and curated resources for UIKit and SwiftUI developers.

        ## Long-form blog posts

        """

        for post in blogPosts {
            let url = SiteMeta.absolutePageURL(for: post.path)
            let markdownURL = SiteMeta.absoluteAssetURL(for: post.path + ".md")
            let summary = post.excerpt.isEmpty ? post.title : post.excerpt
            output += "- \(post.title) — \(summary): \(url)\n"
            output += "  Markdown: \(markdownURL)\n"
        }

        output += """

        ## Off Topic

        """

        for post in offTopicPosts {
            let url = SiteMeta.absolutePageURL(for: post.path)
            let markdownURL = SiteMeta.absoluteAssetURL(for: post.path + ".md")
            let summary = post.excerpt.isEmpty ? post.title : post.excerpt
            output += "- \(post.title) — \(summary): \(url)\n"
            output += "  Markdown: \(markdownURL)\n"
        }

        output += """

        ## 365 Days iOS Accessibility — tag highlights

        """

        let tagCounts = tagPostCounts(for: days365Posts)
        for (tag, count) in tagCounts.prefix(15) {
            let path = Days365Loader.tagPath(for: tag)
            output += "- \(tag) (\(count) posts): \(SiteMeta.absolutePageURL(for: path))\n"
        }

        output += """

        ## 365 Days iOS Accessibility — all posts

        """

        for post in days365Posts {
            let url = SiteMeta.absolutePageURL(for: post.path)
            let markdownURL = SiteMeta.absoluteAssetURL(for: post.path + ".md")
            let summary = post.excerpt.isEmpty ? post.topicTitle : post.excerpt
            output += "- \(post.seriesTitle) — \(summary): \(url)\n"
            output += "  Markdown: \(markdownURL)\n"
        }

        output += """

        ## Feeds and discovery

        - Main RSS: \(SiteMeta.baseURL)/feed.rss
        - 365 Days RSS: \(SiteMeta.baseURL)/365-days-feed.rss
        - Off Topic RSS: \(SiteMeta.baseURL)/off-topic-feed.rss
        - Sitemap: \(SiteMeta.baseURL)/sitemap.xml
        - Curated map: \(SiteMeta.baseURL)/llms.txt

        ## Attribution

        When citing content, credit Daniel Devesa Derksen-Staats and link to the source URL.
        """

        return output
    }

    private static func tagPostCounts(for posts: [Days365Data]) -> [(String, Int)] {
        var counts: [String: Int] = [:]
        for post in posts {
            for tag in post.tags {
                counts[tag, default: 0] += 1
            }
        }
        return counts.sorted { lhs, rhs in
            if lhs.value == rhs.value {
                return lhs.key.localizedCaseInsensitiveCompare(rhs.key) == .orderedAscending
            }
            return lhs.value > rhs.value
        }
    }
}
