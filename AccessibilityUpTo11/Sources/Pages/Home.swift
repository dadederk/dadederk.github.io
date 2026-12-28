import Foundation
import Ignite

struct Home: StaticPage {
    var title = "iOS Accessibility Development"
    let description = "Practical tips, articles, and resources to help developers build more accessible iOS apps and other Apple platforms with SwiftUI and UIKit."
    var image: URL? { SiteMeta.imageURL(nil) }
    
    @Environment(\.articles) var articles

    var body: some HTML {
        VStack(alignment: .leading) {
            // Main page heading
            Text("Developing Accessible iOS Apps")
                .pageHeading(breakLongWords: true)

            Text(description)
                .font(.body)
                .class("text-break")
                .horizontalAlignment(.leading)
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
                            ArticleCard(article: article, isSubsection: true)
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
            
            Section {
                Text("Where to start")
                    .font(.title2)
                List {
                    Link("24 common iOS accessibility issues and how to fix them", target: "/post/2024-12-06-01")
                    Link("How to test your app’s accessibility", target: "/post/2020-08-11-01")
                    Link("VoiceOver tips for iOS developers", target: "/365-days-ios-accessibility/tag/voiceover")
                    Link("Building accessible views in SwiftUI", target: "/365-days-ios-accessibility/tag/swiftui")
                }
                .margin(.bottom, .none)
            }
            .padding(.vertical, DesignTokens.Spacing.sectionVertical)

            Divider()

            // Recent Collaborations section (3 most recent from More Content)
            Section {
                headingRow {
                    Text("Collaborations")
                        .font(.title2)
                        .class("text-break")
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
                                description: app.preview ?? app.description,
                                nameOrigin: app.nameOrigin,
                                imagePath: app.imagePath,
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
