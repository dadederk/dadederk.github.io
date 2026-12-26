import Foundation
import Ignite

struct Home: StaticPage {
    var title = "iOS Accessibility Development"
    var description = "Accessibility up to 11! shares practical guidance, posts, and resources to help build more accessible iOS apps."
    var image: URL? { SiteMeta.imageURL(nil) }
    
    @Environment(\.articles) var articles

    var body: some HTML {
        VStack(alignment: .leading) {
            // Main page heading
            Text("Developing Accessible iOS Apps")
                .pageHeading(breakLongWords: true)

            Text("Practical tips, articles, and resources to help developers build more accessible apps for iOS, iPadOS, and visionOS with SwiftUI and UIKit.")
                .font(.body)
                .class("text-break")
                .horizontalAlignment(.leading)
                .padding(.bottom, DesignTokens.Spacing.introductionBottom)

            Text {
                "Explore "
                Link("common iOS accessibility issues", target: "/post/2024-12-06-01")
                ", "
                Link("VoiceOver", target: "/365-days-ios-accessibility/tag/voiceover")
                ", "
                Link("SwiftUI accessibility", target: "/365-days-ios-accessibility/tag/swiftui")
                ", and "
                Link("accessibility testing", target: "/post/2020-08-11-01")
                "."
            }
            .font(.body)
            .padding(.bottom, DesignTokens.Spacing.sectionVertical)
            
            // Recent Posts section (3 most recent)
            Section {
                headingRow {
                    Text("Posts")
                        .font(.title2)
                    Link("See All", target: "/blog")
                        .attribute("aria-label", "See All blog posts")
                        .font(.body)
                }
                
                let recentArticles = articles.all.sorted(by: \.date, order: .reverse).prefix(3)
                
                if !recentArticles.isEmpty {
                    cardGrid {
                        ForEach(recentArticles) { article in
                            ArticlePreview(for: article)
                                .articlePreviewStyle(HomeArticlePreviewStyle())
                                .width(4)
                        }
                    }
                } else {
                    Text("No blog posts available yet.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
            
            Divider()
            
            // Recent Collaborations section (3 most recent from More Content)
            Section {
                headingRow {
                    Text("Collaborations")
                        .font(.title2)
                    Link("See All", target: "/about#publications")
                        .attribute("aria-label", "See All collaborations")
                        .font(.body)
                }
                
                // Get the 3 most recent content items (already sorted by date)
                let allContentItems = MarkdownContentLoader.loadAllContentItems()
                    .prefix(3)
                
                if !allContentItems.isEmpty {
                    cardGrid {
                        ForEach(allContentItems) { contentItem in
                            ContentCard(item: contentItem)
                                .width(4)
                        }
                    }
                } else {
                    Text("No collaborations available yet.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
            .padding(.top, DesignTokens.Spacing.sectionVertical)
            
            Divider()
            
            // Recent #365DaysIOSAccessibility section (3 most recent)
            Section {
                headingRow {
                    Text("#365DaysIOSAccessibility")
                        .font(.title2)
                        .class("text-break")
                    Link("See All", target: "/365-days-ios-accessibility")
                        .attribute("aria-label", "See All 365 Days accessibility tips")
                        .font(.body)
                }
                
                let recent365Posts = Days365Loader.loadPosts().prefix(3)
                
                if !recent365Posts.isEmpty {
                    cardGrid {
                        ForEach(recent365Posts) { post in
                            Days365AsArticlePreview(post: post)
                                .width(4)
                        }
                    }
                } else {
                    Text("No 365 days posts available yet.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
            .padding(.top, DesignTokens.Spacing.sectionVertical)

            Divider()

            Section {
                headingRow {
                    Text("Apps")
                        .font(.title2)
                    Link("See All", target: "/apps")
                        .attribute("aria-label", "See All apps")
                        .font(.body)
                }

                let featuredSlugs = ["xarra", "retrorapid", "imonstickers"]
                let appsBySlug = Dictionary(
                    uniqueKeysWithValues: AppsData.loadContent().apps.map { ($0.slug, $0) }
                )
                let featuredApps = featuredSlugs.compactMap { appsBySlug[$0] }

                if !featuredApps.isEmpty {
                    cardGrid {
                        ForEach(featuredApps) { app in
                            AppCard(
                                slug: app.slug,
                                title: app.title,
                                subtitle: app.subtitle,
                                description: app.description,
                                nameOrigin: app.nameOrigin,
                                imagePath: app.imagePath,
                                imageDescription: app.imageDescription,
                                platforms: app.platforms,
                                actions: app.actions
                            )
                            .width(4)
                        }
                    }
                }
            }
            .padding(.top, DesignTokens.Spacing.sectionVertical)
        }
    }
}

// Custom article preview style for Home page that limits description to ~8 lines
struct HomeArticlePreviewStyle: @preconcurrency ArticlePreviewStyle {
    @MainActor func body(content: Article) -> any HTML {
        Card(imageName: content.image) {
            Text(content.description)
                .lineLimit(8)
                .class("text-break")
                .margin(.bottom, .none)
        } header: {
            Text {
                Link(content)
            }
            .font(.title2)
            .class("text-break")
            .foregroundStyle(.body)
        } footer: {
            let tagLinks = content.tagLinks()
            
            if let tagLinks {
                HStack(alignment: .center, spacing: 4) {
                    ForEach(tagLinks) { link in
                        link
                    }
                }
                .style(.flexWrap, "wrap")
                .margin(.top, -5)
            }
        }
    }
}
