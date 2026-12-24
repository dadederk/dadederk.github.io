import Foundation
import Ignite

struct MainLayout: Layout {
    @Environment(\.page) var page
    @Environment(\.site) var site
    @Environment(\.author) var author
    @Environment(\.articles) var articles
    
    @MainActor var body: some Document {
        let pagePath = page.url.path
        let isPostContentPage = pagePath.hasPrefix("/post/")
            || pagePath.hasPrefix("/365-days-ios-accessibility/day-")
            || pagePath.hasPrefix("/off-topic/")
        let horizontalContentPadding = isPostContentPage ? 12 : 20
        let meta = metaContext()
        let assetVersion = "2026-12-24-2"
        let isPaginatedListing = pagePath.contains("/page-")
        let isUtilityPage = pagePath.hasSuffix("/open")
        let shouldNoIndex = isPaginatedListing || isUtilityPage
        let robotsContent = shouldNoIndex
            ? "noindex, follow"
            : "index, follow, max-snippet:-1, max-image-preview:large"
        let googlebotContent = shouldNoIndex ? "noindex, follow" : "index, follow"
        
        PlainDocument {
            Head {
                MetaTag.utf8
                MetaTag.flexibleViewport

                if !meta.description.isEmpty {
                    MetaTag(name: "description", content: HTMLMetadataEscaper.attribute(meta.description))
                }

                if !author.isEmpty {
                    MetaTag(name: "author", content: HTMLMetadataEscaper.attribute(author))
                }

                MetaTag.generator
                Title(HTMLMetadataEscaper.text(meta.title))

                MetaLink.standardCSS
                MetaLink(href: "/css/prism-xcode-dark.css", rel: "stylesheet")
                    .data("highlight-theme", "xcode-dark")
                MetaLink(href: "/css/prism-xcode-light.css", rel: "stylesheet")
                    .data("highlight-theme", "xcode-light")
                MetaLink(href: "/css/prism-plugins.css", rel: "stylesheet")
                MetaLink.iconCSS
                MetaLink(href: meta.absoluteURL, rel: "canonical")

                if let markdownAlternatePath = Self.markdownAlternatePath(for: pagePath) {
                    MetaLink(href: markdownAlternatePath, rel: "alternate")
                        .customAttribute(name: "type", value: "text/markdown")
                }

                if pagePath == "/off-topic" || pagePath.hasPrefix("/off-topic/") {
                    MetaLink(href: "/off-topic-feed.rss", rel: "alternate")
                        .customAttribute(name: "type", value: "application/rss+xml")
                        .customAttribute(name: "title", value: "Off Topic RSS Feed")
                }

                MetaTag(property: "og:site_name", content: HTMLMetadataEscaper.attribute(site.name))
                MetaTag(property: "og:image", content: HTMLMetadataEscaper.attribute(meta.imageURL))
                MetaTag(name: "twitter:image", content: HTMLMetadataEscaper.attribute(meta.imageURL))
                MetaTag(property: "og:title", content: HTMLMetadataEscaper.attribute(meta.title))
                MetaTag(name: "twitter:title", content: HTMLMetadataEscaper.attribute(meta.title))

                if !meta.description.isEmpty {
                    MetaTag(property: "og:description", content: HTMLMetadataEscaper.attribute(meta.description))
                    MetaTag(name: "twitter:description", content: HTMLMetadataEscaper.attribute(meta.description))
                }

                MetaTag(property: "og:url", content: HTMLMetadataEscaper.attribute(meta.absoluteURL))

                if let twitterDomain = Self.twitterDomain(from: page.url) {
                    MetaTag(name: "twitter:domain", content: HTMLMetadataEscaper.attribute(twitterDomain))
                }

                MetaTag(name: "twitter:card", content: "summary_large_image")
                MetaTag(name: "twitter:dnt", content: "on")

                MetaTag(name: "robots", content: robotsContent)
                MetaTag(name: "googlebot", content: googlebotContent)

                MetaTag(property: "og:type", content: meta.type.rawValue)
                MetaTag(property: "og:locale", content: "en_US")
                MetaTag(property: "og:image:alt", content: HTMLMetadataEscaper.attribute(meta.imageAlt))
                MetaTag(name: "twitter:image:alt", content: HTMLMetadataEscaper.attribute(meta.imageAlt))
                MetaTag(name: "twitter:site", content: "@dadederk")
                MetaTag(name: "twitter:creator", content: "@dadederk")
                
                MetaLink(href: "/css/ignite-core.min.css?v=\(assetVersion)", rel: "stylesheet")
                MetaLink(href: "/custom-navigation.css?v=\(assetVersion)", rel: "stylesheet")
                MetaLink(href: "/Images/Site/Global/a11yupto11favicon.png", rel: "icon")
                MetaLink(href: "/Images/Site/Global/a11yupto11favicon.png", rel: "apple-touch-icon")
                MetaLink(href: SiteMeta.contentLicenseURL, rel: "license")

                Script(code: """
                (function() {
                    // Set theme data attributes immediately
                    document.documentElement.setAttribute('data-light-theme', 'accessibility-up-to11-light');
                    document.documentElement.setAttribute('data-dark-theme', 'accessibility-up-to11-dark-dark');

                    // Apply theme immediately based on system preference
                    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
                    const themeID = prefersDark ? 'accessibility-up-to11-dark-dark' : 'accessibility-up-to11-light';
                    document.documentElement.setAttribute('data-bs-theme', themeID);

                    // Apply syntax highlighting theme immediately
                    const syntaxTheme = getComputedStyle(document.documentElement)
                        .getPropertyValue('--syntax-highlight-theme').trim().replace(/"/g, '');
                    if (syntaxTheme) {
                        document.querySelectorAll('link[data-highlight-theme]').forEach(link => {
                            link.setAttribute('disabled', 'disabled');
                        });
                        const themeLink = document.querySelector(`link[data-highlight-theme="${syntaxTheme}"]`);
                        if (themeLink) {
                            themeLink.removeAttribute('disabled');
                        }
                    }
                })();
                """)
            }
            .standardHeadersDisabled()
            
            Body {
                if pagePath == "/" || pagePath == "/about" {
                    Script(code: SiteIdentityStructuredData.json())
                        .attribute("type", "application/ld+json")
                }

                Link("Skip to main content", target: "#main-content")
                    .class("skip-link")

                LogoNavBar()
                
                // Main content area
                Section {
                    content
                }
                .id("main-content")
                .attribute("role", "main")
                .attribute("tabindex", "-1")
                .padding(.horizontal, horizontalContentPadding)
                .padding(.top, 24)
                .padding(.bottom, 80)
                
                // Footer - Fixed bottom implementation
                Section {
                    HStack(alignment: .center) {
                        Text {
                            "Created in Swift with "
                            Link("Ignite.", target: "https://github.com/twostraws/Ignite")
                        }
                        .class("site-footer-primary")

                        Link(target: "https://swiftforswifts.org/") {
                            Image(decorative: "/Images/Site/Global/swift-for-swifts-small.png")
                                .resizable()
                                .frame(height: .em(2.0))
                            Span("Supporting Swift for Swifts")
                        }
                            .target(.newWindow)
                            .relationship(.noOpener)
                            .class("site-footer-support-link")
                            .style(.display, "inline-flex")
                            .style(.alignItems, "center")
                            .style(.gap, "0.5rem")
                    }
                    .class("site-footer-row")
                    .style(.justifyContent, "center")
                    .style(.width, "100%")
                }
                .position(.fixedBottom)
                .padding(.vertical, 14)
                .horizontalAlignment(.center)
                .style(.backgroundColor, "var(--bs-secondary-bg)")
                .style(.zIndex, "900")
                .border(.gray, edges: .top)
                .ignorePageGutters()
                .attribute("role", "contentinfo")
            }
            .data("current-page", page.url.path)
        }
    }
}

extension MainLayout {
    @MainActor func metaContext() -> MetaContext {
        let path = page.url.path
        let title = page.title
        let defaultType: MetaContext.ContentType = path.hasPrefix("/post/") ? .article : .website

        // 365 Days individual post
        if path.hasPrefix("/365-days-ios-accessibility/") {
            let slug = path.replacingOccurrences(of: "/365-days-ios-accessibility/", with: "")
            if let post = Days365Loader.post(withFileName: slug) {
                return MetaBuilder.days365(post)
            }
        }

        if path.hasPrefix("/off-topic/") {
            let slug = String(path.dropFirst("/off-topic/".count))
            if let post = OffTopicLoader.post(withSlug: slug) {
                return MetaBuilder.page(
                    title: post.title,
                    description: SiteMeta.metaDescription(post.excerpt),
                    path: path,
                    image: post.image,
                    imageAlt: post.title,
                    type: .article
                )
            }
        }

        // Blog post: truncate descriptions via MetaBuilder; images resolved to absolute URLs.
        if path.hasPrefix("/post/") {
            let imageAlt = articles.all.first { $0.path == path }?.imageDescription
            return MetaBuilder.page(
                title: title,
                description: page.description,
                path: path,
                image: page.image?.absoluteString,
                imageAlt: imageAlt,
                type: .article
            )
        }
        
        // App pages
        if path.hasPrefix("/apps/") {
            let remainder = path.replacingOccurrences(of: "/apps/", with: "")
            let components = remainder.split(separator: "/", omittingEmptySubsequences: true)
            if let identifier = components.first {
                let type: UniversalAppPage.AppPageType
                if components.count > 1 {
                    switch components[1] {
                    case "terms": type = .terms
                    case "privacy": type = .privacy
                    case "open": type = .open
                    case "press": type = .press
                    default: type = .main
                    }
                } else {
                    type = .main
                }
                
                let appsData = AppsData.loadContent()
                if let app = appsData.apps.first(where: { $0.slug.lowercased() == identifier.lowercased() }) {
                    return MetaBuilder.app(app, pageType: type)
                }
            }
        }

        if path == "/tags" || path.hasPrefix("/tags/") {
            return blogTagMeta(for: path)
        }
        
        return MetaBuilder.page(
            title: title,
            description: page.description,
            path: path,
            image: page.image?.absoluteString,
            imageAlt: title,
            type: defaultType
        )
    }

    @MainActor func blogTagMeta(for path: String) -> MetaContext {
        if path == "/tags" {
            return MetaBuilder.page(
                title: "All tags",
                description: "Browse all blog post tags on Accessibility up to 11!",
                path: path,
                image: page.image?.absoluteString,
                imageAlt: "All tags",
                type: .website
            )
        }

        let slug = String(path.dropFirst("/tags/".count))
        let tagName = Self.blogTagName(for: slug, articles: articles.all) ?? slug
        let count = articles.all.filter { article in
            article.tags?.contains { $0.convertedToSlug() == slug } ?? false
        }.count
        let postWord = count == 1 ? "post" : "posts"

        return MetaBuilder.page(
            title: "Posts tagged \(tagName)",
            description: "Browse \(count) blog \(postWord) tagged \(tagName).",
            path: path,
            image: page.image?.absoluteString,
            imageAlt: "Posts tagged \(tagName)",
            type: .website
        )
    }

    static func blogTagName(for slug: String, articles: [Article]) -> String? {
        for article in articles {
            guard let tags = article.tags else { continue }
            for tag in tags where tag.convertedToSlug() == slug {
                return tag
            }
        }
        return nil
    }

    private static func twitterDomain(from url: URL) -> String? {
        guard var host = url.host() else { return nil }
        if host.hasPrefix("www.") {
            host = String(host.dropFirst(4))
        }
        return host
    }

    /// Markdown mirror path for blog and 365 post pages only.
    static func markdownAlternatePath(for pagePath: String) -> String? {
        if pagePath.hasPrefix("/post/") {
            let slug = String(pagePath.dropFirst("/post/".count))
            guard !slug.isEmpty else { return nil }
            return "/post/\(slug).md"
        }

        if pagePath.hasPrefix("/365-days-ios-accessibility/day-") {
            let slug = String(pagePath.dropFirst("/365-days-ios-accessibility/".count))
            guard !slug.isEmpty else { return nil }
            return "/365-days-ios-accessibility/\(slug).md"
        }

        if pagePath.hasPrefix("/off-topic/") {
            let slug = String(pagePath.dropFirst("/off-topic/".count))
            guard !slug.isEmpty else { return nil }
            return "/off-topic/\(slug).md"
        }

        return nil
    }
}
