import Foundation
import Ignite

struct Days365TagPage: StaticPage {
    let tag: String
    let pageNumber: Int

    private var tagSlug: String {
        Days365Loader.tagSlug(for: tag)
    }

    private var basePath: String {
        "/365-days-ios-accessibility/tag/\(tagSlug)"
    }

    private func path(forPage page: Int) -> String {
        page == 1 ? basePath : "\(basePath)/page-\(page)"
    }

    private var heading: String {
        switch tagSlug {
        case "advent-of-ios-accessibility":
            return "Advent of iOS Accessibility"
        case "testing":
            return "Accessibility Testing for iOS Developers"
        case "accessibility-settings", "accessibility-history", "accessibility-shortcuts":
            return "\(tag) on iOS"
        default:
            return "\(tag) Accessibility Tips for iOS Developers"
        }
    }

    var title: String {
        pageNumber == 1 ? heading : "\(heading) - Page \(pageNumber)"
    }

    var path: String { path(forPage: pageNumber) }

    var description: String {
        let count = Days365Loader.posts(withTag: tag).count
        if pageNumber == 1 {
            if Self.startingPoints[tagSlug] != nil { return Self.topicIntroduction(for: tag) }
            return "Browse \(count) #365DaysIOSAccessibility post\(count == 1 ? "" : "s") tagged \(tag)."
        }
        return "Page \(pageNumber) of #365DaysIOSAccessibility posts tagged \(tag)."
    }

    var image: URL? {
        let taggedImage = Days365Loader.posts(withTag: tag).first(where: { $0.image != nil })?.image
        return SiteMeta.imageURL(taggedImage)
    }

    var body: some HTML {
        let breadcrumbData = BreadcrumbListStructuredData.json(
            crumbs: BreadcrumbListStructuredData.days365TagCrumbs(tag: tag, pagePath: path)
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
            .padding(.bottom)

            // Page header
            Section {
                headingRow {
                    Text(heading)
                        .font(.title1)
                        .fontWeight(.bold)
                        .class("text-break")

                    let posts = Days365Loader.posts(withTag: tag)
                    Text("\(posts.count) post\(posts.count == 1 ? "" : "s")")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                if pageNumber == 1 {
                    Text(Self.topicIntroduction(for: tag))
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .class("text-break")

                    if let guide = Self.startingPoints[tagSlug] {
                        Text("Where to start")
                            .font(.title2)
                        List {
                            ForEach(guide) { item in
                                ListItem { Link(item.title, target: item.path) }
                            }
                        }
                    }
                }

                let allPosts = Days365Loader.posts(withTag: tag)
                let postsPerPage = Days365TagPagination.postsPerPage
                let startIndex = (pageNumber - 1) * postsPerPage
                let endIndex = min(startIndex + postsPerPage, allPosts.count)
                let postsToShow = startIndex < allPosts.count
                    ? Array(allPosts[startIndex..<endIndex])
                    : []
                let totalPages = Days365TagPagination.totalPages(forPostCount: allPosts.count)

                if !postsToShow.isEmpty {
                    cardGrid {
                        ForEach(postsToShow) { post in
                            Days365AsArticlePreview(post: post, isSubsection: false)
                                .width(4)
                        }
                    }

                    if totalPages > 1 {
                        Section {
                            VStack(spacing: 16) {
                                Text("Showing \(startIndex + 1)-\(endIndex) of \(allPosts.count) posts")
                                    .font(.body)
                                    .foregroundStyle(.secondary)

                                HStack(spacing: 12) {
                                    if pageNumber > 1 {
                                        Link("← Previous", target: path(forPage: pageNumber - 1))
                                            .padding(.vertical, .small)
                                            .padding(.horizontal)
                                            .border(.gray)
                                            .cornerRadius(6)
                                    } else {
                                        Text("← Previous")
                                            .padding(.vertical, .small)
                                            .padding(.horizontal)
                                            .border(.gray)
                                            .cornerRadius(6)
                                            .foregroundStyle(.secondary)
                                            .style(.opacity, "0.6")
                                    }

                                    Spacer()

                                    Text("Page \(pageNumber) of \(totalPages)")
                                        .font(.body)
                                        .foregroundStyle(.secondary)

                                    Spacer()

                                    if pageNumber < totalPages {
                                        Link("Next →", target: path(forPage: pageNumber + 1))
                                            .padding(.vertical, .small)
                                            .padding(.horizontal)
                                            .border(.gray)
                                            .cornerRadius(6)
                                    } else {
                                        Text("Next →")
                                            .padding(.vertical, .small)
                                            .padding(.horizontal)
                                            .border(.gray)
                                            .cornerRadius(6)
                                            .foregroundStyle(.secondary)
                                            .style(.opacity, "0.6")
                                    }
                                }
                            }
                        }
                        .padding(.top)
                        .padding(.horizontal)
                    }
                } else {
                    Text("No posts found with the tag \"\(tag)\".")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.vertical)
                }
            }
            .padding(.bottom)

            Days365AllTagsSection()
        }
        .horizontalAlignment(.leading)
    }
}

extension Days365TagPage {
    struct StartingPoint {
        let title: String
        let path: String
    }

    static let startingPoints: [String: [StartingPoint]] = [
        "voiceover": [
            .init(title: "What should VoiceOver say about a control?", path: "/365-days-ios-accessibility/day-001"),
            .init(title: "When should you group elements?", path: "/365-days-ios-accessibility/day-203"),
            .init(title: "How do you test a whole task with VoiceOver?", path: "/365-days-ios-accessibility/day-220")
        ],
        "swiftui": [
            .init(title: "Hide decorative images from VoiceOver", path: "/365-days-ios-accessibility/day-044"),
            .init(title: "Group related controls without losing their actions", path: "/365-days-ios-accessibility/day-109"),
            .init(title: "Change the order VoiceOver reads a view", path: "/365-days-ios-accessibility/day-227"),
            .init(title: "See how SwiftUI accessibility works in Xarra", path: "/post/2026-09-24-01")
        ],
        "uikit": [
            .init(title: "Give controls a label, value and traits", path: "/365-days-ios-accessibility/day-001"),
            .init(title: "Give a group of controls a name", path: "/365-days-ios-accessibility/day-086"),
            .init(title: "Keep VoiceOver inside a custom modal", path: "/365-days-ios-accessibility/day-207")
        ]
    ]

    static func topicIntroduction(for tag: String) -> String {
        let introductions = [
            "advent-of-ios-accessibility": "Explore 24 common accessibility issues in iOS apps, from unlabelled buttons to layouts that break at larger text sizes.",
            "testing": "Set up your device, practise with VoiceOver and Voice Control, and use Xcode and Accessibility Inspector to spot issues before you ship.",
            "custom-actions": "Make swipe gestures and hidden buttons easier to reach with VoiceOver, Switch Control, Full Keyboard Access and Voice Control.",
            "alt-text": "Decide which images need a description, when to mark them as decorative and how to let people add alt text to images they share.",
            "focus-order": "Check the order VoiceOver follows through a screen and learn when to group elements or change their order in UIKit and SwiftUI.",
            "voiceover": "Try navigating a screen with VoiceOver. Can you tell what each control does? How many swipes does it take to get to the one you need?",
            "swiftui": "SwiftUI does a lot for you. Here’s how to check what VoiceOver gets by default and when to give it a hand.",
            "uikit": "Explore how UIKit exposes your views to assistive technologies, from a single button to a custom control with several actions.",
            "accessibilitylabel": "Examples and guidance for writing useful accessibility labels that identify controls clearly without repeating traits, state, or surrounding context.",
            "dynamic-type": "Dynamic Type techniques for readable, resilient iOS layouts that scale with the user's preferred text size without clipping or hiding content.",
            "accessibility-inspector": "Ways to use Accessibility Inspector to audit labels, traits, values, contrast, hit targets, and navigation before testing on a device.",
            "voice-control": "Voice Control implementation and testing guidance for interfaces that remain discoverable and operable without touch.",
            "full-keyboard-access": "Full Keyboard Access patterns for logical focus order, visible focus, keyboard-operable controls, and efficient iPad navigation.",
            "switch-control": "Switch Control guidance for predictable scanning, meaningful grouping, usable actions, and interfaces that do not depend on precise gestures.",
        ]

        return introductions[Days365Loader.tagSlug(for: tag)]
            ?? "Browse practical #365DaysIOSAccessibility notes, examples, and implementation ideas related to \(tag)."
    }
}

enum Days365TagPagination {
    static let postsPerPage = 12

    static func totalPages(forPostCount count: Int) -> Int {
        max(1, (count + postsPerPage - 1) / postsPerPage)
    }
}
