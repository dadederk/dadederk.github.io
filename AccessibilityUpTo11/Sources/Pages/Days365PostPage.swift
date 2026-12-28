import Foundation
import Ignite

struct Days365PostPage: StaticPage {
    let post: Days365Data
    
    var title: String { post.seoTitle }
    var path: String { post.path }
    var description: String {
        SiteMeta.metaDescription(post.preview ?? post.excerpt)
    }

    /// Each post uses its lead image for sharing, with a site-logo fallback.
    var image: URL? {
        SiteMeta.imageURL(post.image)
    }

    @MainActor var body: some HTML {
        let meta = MetaBuilder.days365(post)
        let structuredData = BlogPostingStructuredData.json(
            for: .init(
                headline: post.topicTitle,
                description: meta.description,
                authorName: post.author.isEmpty ? "Dani Devesa Derksen-Staats" : post.author,
                authorURL: SiteMeta.authorPageURL,
                datePublished: post.date,
                dateModified: post.modifiedDate ?? post.date,
                pageURL: SiteMeta.absolutePageURL(for: post.path),
                keywords: post.tags.joined(separator: ", "),
                imagePath: meta.image,
                articleSection: "#365DaysIOSAccessibility"
            )
        )

        Script(code: structuredData)
            .attribute("type", "application/ld+json")

        let breadcrumbData = BreadcrumbListStructuredData.json(
            crumbs: BreadcrumbListStructuredData.days365PostCrumbs(for: post)
        )
        Script(code: breadcrumbData)
            .attribute("type", "application/ld+json")

        VStack(alignment: .leading) {
            // Breadcrumb navigation
            Section {
                Link("#365DaysIOSAccessibility", target: "/365-days-ios-accessibility")
                    .foregroundStyle(.primary)
                    .font(.body)
                    .class("text-break")
                    .horizontalAlignment(.leading)
            }
            .horizontalAlignment(.leading)
            
            PostHeader(
                title: post.topicTitle,
                date: post.date,
                author: post.author,
                tags: post.tagLinks(),
                seriesLabel: post.title
            )

            postContent(for: post.path) {
                MarkdownRenderer(content: post.content)
            }

            // Related posts section
            let relatedPosts = Days365Loader.relatedPosts(for: post)
            RelatedPostsSection(relatedPosts: relatedPosts)

            Text {
                "Found this tip useful? Share it with your team or "
                Link("try one of my apps", target: "/apps")
                "."
            }
            .padding(.top, DesignTokens.Spacing.sectionVertical)

            // Attribution for this post
            Section {
                VStack(alignment: .leading) {
                    Divider()
                        .padding(.vertical)

                    Text {
                        "Content © Daniel Devesa Derksen-Staats on "
                        Link("Accessibility up to 11!", target: SiteMeta.baseURL)
                        " is licensed under "
                        Link("CC BY 4.0", target: SiteMeta.contentLicenseURL)
                        ". "
                        Link("License details", target: SiteMeta.contentLicensePath)
                    }
                    .font(.body)
                    .foregroundStyle(.secondary)
                }
                .horizontalAlignment(.leading)
            }
            
            // Navigation to other posts
            Section {
                let allPosts = Days365Loader.loadPosts()
                let currentIndex = allPosts.firstIndex(where: { $0.fileName == post.fileName }) ?? 0
                
                Divider()
                    .padding(.top)
                
                HStack {
                    // Previous post (newer)
                    if currentIndex > 0 {
                        let previousPost = allPosts[currentIndex - 1]
                        Link("← Day \(previousPost.dayNumber)", target: previousPost.path)
                            .padding(.vertical, .small)
                            .padding(.horizontal)
                            .border(.gray)
                            .cornerRadius(6)
                    } else {
                        Spacer()
                    }
                    
                    Spacer()
                    
                    // Next post (older)
                    if currentIndex < allPosts.count - 1 {
                        let nextPost = allPosts[currentIndex + 1]
                        Link("Day \(nextPost.dayNumber) →", target: nextPost.path)
                            .padding(.vertical, .small)
                            .padding(.horizontal)
                            .border(.gray)
                            .cornerRadius(6)
                    }
                }
            }
            .padding(.bottom)
        }
        .horizontalAlignment(.leading)
        .style(.overflowWrap, "anywhere")
    }
}
