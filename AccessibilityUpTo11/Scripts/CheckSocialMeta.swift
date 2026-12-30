import Foundation

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

enum LogStage: String {
    case build = "Build"
    case socialMetadata = "Social Metadata"

    var emoji: String {
        switch self {
        case .build: "🏗️"
        case .socialMetadata: "🔎"
        }
    }
}

enum Log {
    static func step(_ stage: LogStage, _ message: String) {
        line("⏳ \(stage.emoji) \(stage.rawValue): \(message)")
    }

    static func success(_ stage: LogStage, _ message: String) {
        line("✅ \(stage.emoji) \(stage.rawValue): \(message)")
    }

    static func failure(_ stage: LogStage, _ message: String) {
        line("❌ \(stage.emoji) \(stage.rawValue): \(message)")
    }

    static func detail(_ message: String) {
        line("   • \(message)")
    }

    private static func line(_ message: String) {
        print(message)
        fflush(stdout)
    }
}

struct MetaTagEntry {
    let name: String?
    let property: String?
    let content: String
}

struct PageCheck {
    let label: String
    let relativePath: String
    let expectsFallbackImage: Bool
    let expectedImageSubstring: String?
    let expectedDescriptionSubstring: String?
    let expectedTitleSubstring: String?
    let expectedJSONLDHeadlineSubstring: String?
    let expectedPageHeadingSubstring: String?
    let requiresAbsoluteImageURLs: Bool
    let maxDescriptionLength: Int?
}

struct PageResult {
    let label: String
    let relativePath: String
    let failures: [String]
}

let fallbackImagePath = "/Images/Site/Global/LogoShare.png"
let fallbackImageURL = "https://accessibilityupto11.com\(fallbackImagePath)"

func main() -> Int32 {
    let projectDirectory = resolveProjectDirectory()
    let buildDirectory = resolveBuildDirectory(projectDirectory: projectDirectory)
    let shouldBuild = CommandLine.arguments.contains("--build")
    let noBuild = CommandLine.arguments.contains("--no-build")

    do {
        let generated = try buildSiteIfNeeded(
            forceBuild: shouldBuild,
            allowAutoBuild: !noBuild,
            projectDirectory: projectDirectory,
            buildDirectory: buildDirectory
        )
        // A normal build already ran this script on the staged pages with --no-build.
        if generated && buildDirectory.standardizedFileURL.path == projectDirectory.appendingPathComponent("Build").standardizedFileURL.path {
            return 0
        }
    } catch {
        Log.failure(.build, "failed to prepare generated site: \(error.localizedDescription)")
        return 1
    }

    let checks = pageChecks()
    Log.step(.socialMetadata, "validating \(checks.count) representative pages")
    var results = checks.map { check in
        let result = runChecks(for: check, buildDirectory: buildDirectory)
        printResult(result)
        return result
    }
    let siteWideResult = runSiteWideChecks(buildDirectory: buildDirectory)
    printResult(siteWideResult)
    results.append(siteWideResult)
    printSummary(results)

    let hasFailures = results.contains { !$0.failures.isEmpty }
    return hasFailures ? 1 : 0
}

func buildSiteIfNeeded(
    forceBuild: Bool,
    allowAutoBuild: Bool,
    projectDirectory: URL,
    buildDirectory: URL
) throws -> Bool {
    if !forceBuild && FileManager.default.fileExists(atPath: buildDirectory.path) {
        Log.success(.socialMetadata, "using existing Build directory")
        Log.detail(buildDirectory.path)
        return false
    }

    if !allowAutoBuild {
        throw NSError(domain: "CheckSocialMeta", code: 2, userInfo: [
            NSLocalizedDescriptionKey: """
            Build directory not found at \(buildDirectory.path).
            Run `swift run` first, set SOCIAL_META_BUILD_DIR, or call this script with --build.
            """
        ])
    }

    Log.step(.build, "running swift run before validation")
    let process = Process()
    process.currentDirectoryURL = projectDirectory
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["swift", "run", "--force-resolved-versions", "AccessibilityUpTo11", "build"]

    var environment = ProcessInfo.processInfo.environment
    environment["SWIFTPM_MODULECACHE_OVERRIDE"] = "/tmp/swiftpm-module-cache"
    environment["CLANG_MODULE_CACHE_PATH"] = "/tmp/clang-module-cache"
    environment.removeValue(forKey: "SKIP_SOCIAL_META_CHECK")
    process.environment = environment

    try process.run()
    process.waitUntilExit()

    if process.terminationStatus != 0 {
        throw NSError(domain: "CheckSocialMeta", code: Int(process.terminationStatus), userInfo: [
            NSLocalizedDescriptionKey: "swift run exited with status \(process.terminationStatus)"
        ])
    }

    return true
}

func loadHTML(at fileURL: URL) throws -> String {
    try String(contentsOf: fileURL, encoding: .utf8)
}

func extractMetaTags(from html: String) -> [MetaTagEntry] {
    guard let regex = try? NSRegularExpression(pattern: #"<meta\s+[^>]*>"#, options: [.caseInsensitive]) else {
        return []
    }

    let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
    let matches = regex.matches(in: html, options: [], range: nsRange)

    return matches.compactMap { match in
        guard let range = Range(match.range, in: html) else { return nil }
        let tagString = String(html[range])
        let content = extractAttribute(named: "content", in: tagString) ?? ""
        let name = extractAttribute(named: "name", in: tagString)
        let property = extractAttribute(named: "property", in: tagString)
        return MetaTagEntry(name: name, property: property, content: content)
    }
}

func assertSingleCanonical(in html: String) -> String? {
    guard let regex = try? NSRegularExpression(pattern: #"<link\s+[^>]*rel="canonical"[^>]*>"#, options: [.caseInsensitive]) else {
        return "Could not compile canonical regex."
    }

    let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
    let matches = regex.matches(in: html, options: [], range: nsRange)

    if matches.count != 1 {
        return "Expected exactly 1 canonical link, found \(matches.count)."
    }

    guard let range = Range(matches[0].range, in: html),
          let href = extractAttribute(named: "href", in: String(html[range]))
    else {
        return "Canonical link is missing an href."
    }

    if !href.hasPrefix("https://accessibilityupto11.com/") {
        return "Canonical URL must be absolute: \(href)"
    }

    if let components = URLComponents(string: href),
       components.path != "/",
       !components.path.hasSuffix("/"),
       !(components.path.split(separator: "/").last?.contains(".") ?? false) {
        return "Canonical page URL must end in a slash: \(href)"
    }

    return nil
}

func assertMetaTagsAreWellFormed(in html: String) -> String? {
    guard let tagRegex = try? NSRegularExpression(
        pattern: #"<meta\s+[^>]*>"#,
        options: [.caseInsensitive]
    ), let strictRegex = try? NSRegularExpression(
        pattern: #"^<meta(?:\s+(?:charset|name|property|content|http-equiv)="[^"]*")+\s*/>$"#,
        options: [.caseInsensitive]
    ) else {
        return "Could not compile metadata validation regex."
    }

    let fullRange = NSRange(html.startIndex..<html.endIndex, in: html)
    for match in tagRegex.matches(in: html, range: fullRange) {
        guard let range = Range(match.range, in: html) else { continue }
        let tag = String(html[range])
        let tagRange = NSRange(tag.startIndex..<tag.endIndex, in: tag)
        guard strictRegex.firstMatch(in: tag, range: tagRange)?.range == tagRange else {
            return "Malformed meta tag: \(tag.prefix(180))"
        }
    }

    return nil
}

func assertIndexablePageHasOneH1(in html: String) -> String? {
    if html.contains(#"<meta name="robots" content="noindex"#) {
        return nil
    }

    guard let regex = try? NSRegularExpression(pattern: #"<h1(?:\s|>)"#, options: [.caseInsensitive]) else {
        return "Could not compile h1 validation regex."
    }
    let range = NSRange(html.startIndex..<html.endIndex, in: html)
    let count = regex.numberOfMatches(in: html, range: range)
    return count == 1 ? nil : "Expected exactly 1 h1 on an indexable page, found \(count)."
}

func brokenInternalLink(in html: String, buildDirectory: URL) -> String? {
    guard let regex = try? NSRegularExpression(
        pattern: #"href="([^"]+)""#,
        options: [.caseInsensitive]
    ) else {
        return "Could not compile link validation regex."
    }

    let range = NSRange(html.startIndex..<html.endIndex, in: html)
    for match in regex.matches(in: html, range: range) {
        guard let valueRange = Range(match.range(at: 1), in: html) else { continue }
        let target = decodeHTMLEntities(String(html[valueRange]))

        if target.hasPrefix("#") || target.hasPrefix("mailto:") || target.hasPrefix("tel:") || target.contains("://") {
            continue
        }
        guard target.hasPrefix("/") else {
            return "Relative internal link should be root-relative: \(target)"
        }
        guard !target.hasPrefix("//") else { continue }

        let path = target.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? target
        if path == "/" { continue }

        let relative = String(path.dropFirst())
        let file = buildDirectory.appendingPathComponent(relative)
        let directoryIndex = file.appendingPathComponent("index.html")
        if !FileManager.default.fileExists(atPath: file.path),
           !FileManager.default.fileExists(atPath: directoryIndex.path) {
            return "Internal link target does not exist in the build: \(target)"
        }
    }

    return nil
}

func assertSingleTwitterCard(in tags: [MetaTagEntry]) -> String? {
    let cards = tags.filter { $0.name == "twitter:card" }
    if cards.count != 1 {
        return "Expected exactly 1 twitter:card tag, found \(cards.count)."
    }

    return nil
}

func assertHasImageTags(in tags: [MetaTagEntry], requiresAbsoluteImageURLs: Bool) -> String? {
    let ogImages = tags.filter { $0.property == "og:image" }
    let twitterImages = tags.filter { $0.name == "twitter:image" }

    if ogImages.count != 1 {
        return "Expected exactly 1 og:image tag, found \(ogImages.count)."
    }

    if twitterImages.count != 1 {
        return "Expected exactly 1 twitter:image tag, found \(twitterImages.count)."
    }

    if requiresAbsoluteImageURLs {
        let hasAbsoluteOG = ogImages.contains { $0.content.hasPrefix("https://") }
        let hasAbsoluteTwitter = twitterImages.contains { $0.content.hasPrefix("https://") }

        if !hasAbsoluteOG {
            return "Expected at least one absolute og:image URL."
        }

        if !hasAbsoluteTwitter {
            return "Expected at least one absolute twitter:image URL."
        }
    }

    return nil
}

func assertHasAccessibleImageAlt(in tags: [MetaTagEntry]) -> String? {
    let ogAlt = tags.first { $0.property == "og:image:alt" }?.content.trimmingCharacters(in: .whitespacesAndNewlines)
    let twitterAlt = tags.first { $0.name == "twitter:image:alt" }?.content.trimmingCharacters(in: .whitespacesAndNewlines)

    if ogAlt?.isEmpty != false {
        return "Missing or empty og:image:alt tag."
    }

    if twitterAlt?.isEmpty != false {
        return "Missing or empty twitter:image:alt tag."
    }

    return nil
}

func assertHasDescription(
    in tags: [MetaTagEntry],
    expectedSubstring: String?,
    maxLength: Int?
) -> String? {
    let htmlDescriptions = tags.filter { $0.name == "description" }
    let ogDescriptions = tags.filter { $0.property == "og:description" }
    let twitterDescriptions = tags.filter { $0.name == "twitter:description" }

    for (label, entries) in [
        ("description", htmlDescriptions),
        ("og:description", ogDescriptions),
        ("twitter:description", twitterDescriptions)
    ] {
        if entries.count != 1 {
            return "Expected exactly 1 \(label) tag, found \(entries.count)."
        }

        if entries.first?.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
            return "Missing or empty \(label) tag."
        }
    }

    let htmlDescription = htmlDescriptions[0].content.trimmingCharacters(in: .whitespacesAndNewlines)
    let ogDescription = ogDescriptions[0].content.trimmingCharacters(in: .whitespacesAndNewlines)
    let twitterDescription = twitterDescriptions[0].content.trimmingCharacters(in: .whitespacesAndNewlines)

    if htmlDescription != ogDescription || htmlDescription != twitterDescription {
        return "Description tags do not match across HTML, OG, and Twitter."
    }

    if let maxLength, htmlDescription.count > maxLength {
        return "Description length \(htmlDescription.count) exceeds maximum \(maxLength)."
    }

    if let expectedSubstring {
        if !htmlDescription.localizedCaseInsensitiveContains(expectedSubstring) {
            return "Description does not contain expected text: \(expectedSubstring)"
        }
    }

    return nil
}

func assertHasTitle(in html: String, expectedSubstring: String?) -> String? {
    guard let regex = try? NSRegularExpression(pattern: #"<title>([^<]+)</title>"#, options: [.caseInsensitive]) else {
        return "Could not compile title regex."
    }

    let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
    let matches = regex.matches(in: html, options: [], range: nsRange)

    if matches.count != 1 {
        return "Expected exactly 1 title tag, found \(matches.count)."
    }

    guard let matchRange = Range(matches[0].range(at: 1), in: html) else {
        return "Could not read title tag content."
    }

    let title = String(html[matchRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    if title.isEmpty {
        return "Missing or empty title tag."
    }

    if let expectedSubstring {
        if !title.localizedCaseInsensitiveContains(expectedSubstring) {
            return "Title does not contain expected text: \(expectedSubstring)"
        }
    }

    return nil
}

func assertBlogPostingHeadline(in html: String, expectedSubstring: String?) -> String? {
    guard let expectedSubstring else { return nil }

    guard let regex = try? NSRegularExpression(
        pattern: #"<script type="application/ld\+json">(\{"headline":"([^"]+)"[^<]*"@type":"BlogPosting"[^<]*\})</script>"#,
        options: []
    ) else {
        return "Could not compile BlogPosting JSON-LD regex."
    }

    let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
    let matches = regex.matches(in: html, options: [], range: nsRange)

    if matches.isEmpty {
        // JSON key order varies; fall back to a simpler search.
        if !html.contains(#""headline":"\#(expectedSubstring)"#) {
            return "BlogPosting JSON-LD headline does not contain expected text: \(expectedSubstring)"
        }
        return nil
    }

    guard let headlineRange = Range(matches[0].range(at: 2), in: html) else {
        return "Could not read BlogPosting JSON-LD headline."
    }

    let headline = String(html[headlineRange])
    if !headline.localizedCaseInsensitiveContains(expectedSubstring) {
        return "BlogPosting JSON-LD headline '\(headline)' does not contain expected text: \(expectedSubstring)"
    }

    return nil
}

func assertPrimaryHeading(in html: String, expectedSubstring: String?) -> String? {
    guard let expectedSubstring else { return nil }

    guard let regex = try? NSRegularExpression(pattern: #"<h1[^>]*>([^<]+)</h1>"#, options: [.caseInsensitive]) else {
        return "Could not compile h1 regex."
    }

    let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
    let matches = regex.matches(in: html, options: [], range: nsRange)

    if matches.count != 1 {
        return "Expected exactly 1 h1 tag, found \(matches.count)."
    }

    guard let headingRange = Range(matches[0].range(at: 1), in: html) else {
        return "Could not read h1 content."
    }

    let heading = String(html[headingRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    if !heading.localizedCaseInsensitiveContains(expectedSubstring) {
        return "Primary heading '\(heading)' does not contain expected text: \(expectedSubstring)"
    }

    return nil
}

func assertUsesFallbackImageWhenExpected(
    in tags: [MetaTagEntry],
    expectsFallbackImage: Bool,
    expectedImageSubstring: String?
) -> String? {
    let imageValues = tags
        .filter { $0.property == "og:image" || $0.name == "twitter:image" }
        .map(\.content)

    if expectsFallbackImage {
        let usesFallback = imageValues.contains { $0.contains(fallbackImagePath) || $0 == fallbackImageURL }
        if !usesFallback {
            return "Expected fallback image \(fallbackImagePath), but it was not found."
        }
    }

    if let expectedImageSubstring {
        let containsExpectedImage = imageValues.contains { $0.contains(expectedImageSubstring) }
        if !containsExpectedImage {
            return "Expected image containing '\(expectedImageSubstring)' was not found."
        }
    }

    return nil
}

/// Fragment links and dialog references must resolve within the generated document.
func localReferenceFailures(in html: String) -> [String] {
    var ids = [String: Int]()
    var references = Set<String>()
    let pattern = #/\s(id|href|aria-controls|aria-labelledby|data-bs-target)="([^"]+)"/#
    for match in html.matches(of: pattern) {
        let value = String(match.2)
        switch match.1 {
        case "id":
            ids[value, default: 0] += 1
        case "href", "data-bs-target":
            if value.hasPrefix("#"), value.count > 1 {
                references.insert(String(value.dropFirst()))
            }
        default:
            references.formUnion(value.split(separator: " ").map(String.init))
        }
    }
    return references.sorted().compactMap { id in
        let count = ids[id, default: 0]
        return count == 1 ? nil : "Expected one target for #\(id), found \(count)."
    }
}

func runChecks(for check: PageCheck, buildDirectory: URL) -> PageResult {
    let fileURL = buildDirectory.appendingPathComponent(check.relativePath)
    var failures: [String] = []

    do {
        let html = try loadHTML(at: fileURL)
        if check.relativePath == "about/index.html" {
            failures += localReferenceFailures(in: html)
        }
        let tags = extractMetaTags(from: html)

        if let failure = assertMetaTagsAreWellFormed(in: html) {
            failures.append(failure)
        }

        if let failure = assertSingleCanonical(in: html) {
            failures.append(failure)
        }

        if let failure = assertSingleTwitterCard(in: tags) {
            failures.append(failure)
        }

        if let failure = assertHasImageTags(in: tags, requiresAbsoluteImageURLs: check.requiresAbsoluteImageURLs) {
            failures.append(failure)
        }

        if let failure = assertHasAccessibleImageAlt(in: tags) {
            failures.append(failure)
        }

        if let failure = assertHasDescription(
            in: tags,
            expectedSubstring: check.expectedDescriptionSubstring,
            maxLength: check.maxDescriptionLength
        ) {
            failures.append(failure)
        }

        if let failure = assertHasTitle(in: html, expectedSubstring: check.expectedTitleSubstring) {
            failures.append(failure)
        }

        if let failure = assertBlogPostingHeadline(
            in: html,
            expectedSubstring: check.expectedJSONLDHeadlineSubstring
        ) {
            failures.append(failure)
        }

        if let failure = assertPrimaryHeading(
            in: html,
            expectedSubstring: check.expectedPageHeadingSubstring
        ) {
            failures.append(failure)
        }

        if let failure = assertUsesFallbackImageWhenExpected(
            in: tags,
            expectsFallbackImage: check.expectsFallbackImage,
            expectedImageSubstring: check.expectedImageSubstring
        ) {
            failures.append(failure)
        }
    } catch {
        failures.append("Failed to load page at \(check.relativePath): \(error.localizedDescription)")
    }

    return PageResult(label: check.label, relativePath: check.relativePath, failures: failures)
}

/// Numbered 365 Days archives need a route back and controls that wrap on narrow screens.
/// Retired routes are redirects and have no navigation of their own.
func archivePaginationFailure(in html: String, path: String) -> String? {
    guard let route = path.wholeMatch(of: #/(365-days-ios-accessibility(?:/tag/[^/]+)?)/page-([0-9]+)/index\.html/#),
          let page = Int(route.2), !html.contains(#"http-equiv="refresh""#) else { return nil }

    guard let navigation = html.firstMatch(of: #/(?s)<nav\b[^>]*aria-label="Post pages"[^>]*>(.*?)</nav>/#)?.1 else {
        return "Missing labelled post navigation"
    }
    guard navigation.contains(#/flex-wrap:\s*wrap\b/#) else {
        return "Post navigation must allow links to wrap"
    }
    let previous = page == 2 ? "/\(route.1)/" : "/\(route.1)/page-\(page - 1)/"
    guard navigation.matches(of: #/<a\b[^>]*>/#).contains(where: {
        $0.0.contains(#"rel="prev""#) && $0.0.contains(#"href="\#(previous)""#)
    }) else {
        return "Missing previous page link to \(previous)"
    }
    return nil
}

func runSiteWideChecks(buildDirectory: URL) -> PageResult {
    var failures: [String] = []
    guard let enumerator = FileManager.default.enumerator(
        at: buildDirectory,
        includingPropertiesForKeys: [.isRegularFileKey],
        options: [.skipsHiddenFiles]
    ) else {
        return PageResult(
            label: "Site-wide HTML integrity",
            relativePath: "Build/**/*.html",
            failures: ["Could not enumerate generated HTML."]
        )
    }

    for case let file as URL in enumerator where file.pathExtension.lowercased() == "html" {
        do {
            let html = try loadHTML(at: file)
            let relative = file.path.replacingOccurrences(of: buildDirectory.path + "/", with: "")
            if let failure = archivePaginationFailure(in: html, path: relative) {
                failures.append("\(relative): \(failure)")
            }
            if let failure = assertMetaTagsAreWellFormed(in: html) {
                failures.append("\(relative): \(failure)")
            }
            if let failure = assertSingleCanonical(in: html) {
                failures.append("\(relative): \(failure)")
            }
            if let failure = assertIndexablePageHasOneH1(in: html) {
                failures.append("\(relative): \(failure)")
            }
            if let failure = brokenInternalLink(in: html, buildDirectory: buildDirectory) {
                failures.append("\(relative): \(failure)")
            }
            if failures.count >= 20 { break }
        } catch {
            failures.append("Could not read \(file.lastPathComponent): \(error.localizedDescription)")
        }
    }

    return PageResult(
        label: "Site-wide HTML integrity",
        relativePath: "Build/**/*.html",
        failures: failures
    )
}

func printResult(_ result: PageResult) {
    if result.failures.isEmpty {
        Log.success(.socialMetadata, "\(result.label) (\(result.relativePath))")
    } else {
        Log.failure(.socialMetadata, "\(result.label) (\(result.relativePath))")
        for failure in result.failures {
            Log.detail(failure)
        }
    }
}

func printSummary(_ results: [PageResult]) {
    let passed = results.filter { $0.failures.isEmpty }
    let failed = results.filter { !$0.failures.isEmpty }

    let summary = "\(passed.count) passed, \(failed.count) failed"
    if failed.isEmpty {
        Log.success(.socialMetadata, summary)
    } else {
        Log.failure(.socialMetadata, summary)
    }
}

func pageChecks() -> [PageCheck] {
    [
        PageCheck(
            label: "365 post with lead image",
            relativePath: "365-days-ios-accessibility/day-233/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "imageDay233.jpeg",
            expectedDescriptionSubstring: nil,
            expectedTitleSubstring: "Day 233:",
            expectedJSONLDHeadlineSubstring: "Different ways to interact with apps in visionOS",
            expectedPageHeadingSubstring: "Different ways to interact with apps in visionOS",
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "365 post without lead image uses fallback",
            relativePath: "365-days-ios-accessibility/day-002/index.html",
            expectsFallbackImage: true,
            expectedImageSubstring: nil,
            expectedDescriptionSubstring: nil,
            expectedTitleSubstring: nil,
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "App page uses app icon",
            relativePath: "apps/xarra/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "XarraIcon.png",
            expectedDescriptionSubstring: nil,
            expectedTitleSubstring: nil,
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: nil
        ),
        PageCheck(
            label: "AI job market post uses its robot sketch",
            relativePath: "off-topic/ai-software-engineering-job-market/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "RobotAtWork.png",
            expectedDescriptionSubstring: "both ways when they talk about AI",
            expectedTitleSubstring: "Impact of AI",
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: "Impact of AI",
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "Indie retrospective uses its sketch and custom excerpt",
            relativePath: "off-topic/being-an-indie-dev-these-days/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "IndieYear2026.png",
            expectedDescriptionSubstring: "My indie story for the year",
            expectedTitleSubstring: "indie dev",
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: "indie dev",
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "About page has curated metadata",
            relativePath: "about/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "dani.jpg",
            expectedDescriptionSubstring: "Dani Devesa Derksen-Staats",
            expectedTitleSubstring: nil,
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "365 tag page has route-aware summary",
            relativePath: "365-days-ios-accessibility/tag/testing/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: nil,
            expectedDescriptionSubstring: "#365DaysIOSAccessibility post",
            expectedTitleSubstring: nil,
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "Blog post has share-safe image",
            relativePath: "post/2026-02-22-01/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "RetroRapidWatch.png",
            expectedDescriptionSubstring: nil,
            expectedTitleSubstring: nil,
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "Testing article uses its editorial search description",
            relativePath: "post/2020-08-11-01/index.html",
            expectsFallbackImage: false,
            expectedImageSubstring: "Testing.png",
            expectedDescriptionSubstring: "add an accessibility audit",
            expectedTitleSubstring: "How to test iOS app accessibility",
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        ),
        PageCheck(
            label: "Blog tag page has unique metadata",
            relativePath: "tags/accessibility/index.html",
            expectsFallbackImage: true,
            expectedImageSubstring: nil,
            expectedDescriptionSubstring: "tagged Accessibility",
            expectedTitleSubstring: "Posts tagged Accessibility",
            expectedJSONLDHeadlineSubstring: nil,
            expectedPageHeadingSubstring: nil,
            requiresAbsoluteImageURLs: true,
            maxDescriptionLength: 160
        )
    ]
}

func projectDirectoryURL() -> URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
}

func resolveProjectDirectory() -> URL {
    if let override = ProcessInfo.processInfo.environment["SOCIAL_META_PROJECT_DIR"], !override.isEmpty {
        return URL(fileURLWithPath: override)
    }

    let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    if FileManager.default.fileExists(atPath: cwd.appendingPathComponent("Package.swift").path) {
        return cwd
    }

    return projectDirectoryURL()
}

func resolveBuildDirectory(projectDirectory: URL) -> URL {
    if let override = ProcessInfo.processInfo.environment["SOCIAL_META_BUILD_DIR"], !override.isEmpty {
        return URL(fileURLWithPath: override)
    }

    let cwdBuild = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Build")
    if FileManager.default.fileExists(atPath: cwdBuild.path) {
        return cwdBuild
    }

    return projectDirectory.appendingPathComponent("Build")
}

func extractAttribute(named name: String, in tag: String) -> String? {
    let pattern = #"\#(name)="([^"]*)""#
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
        return nil
    }

    let nsRange = NSRange(tag.startIndex..<tag.endIndex, in: tag)
    guard let match = regex.firstMatch(in: tag, options: [], range: nsRange),
          let range = Range(match.range(at: 1), in: tag)
    else {
        return nil
    }

    return decodeHTMLEntities(String(tag[range]))
}

func decodeHTMLEntities(_ value: String) -> String {
    value
        .replacingOccurrences(of: "&quot;", with: "\"")
        .replacingOccurrences(of: "&#39;", with: "'")
        .replacingOccurrences(of: "&lt;", with: "<")
        .replacingOccurrences(of: "&gt;", with: ">")
        .replacingOccurrences(of: "&amp;", with: "&")
}

exit(main())
