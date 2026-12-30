import Foundation
import Ignite

struct FeaturedBannerImage {
    let path: String
    let description: String
    let invertsInDarkMode: Bool

    init(path: String, description: String, invertsInDarkMode: Bool = false) {
        self.path = path
        self.description = description
        self.invertsInDarkMode = invertsInDarkMode
    }
}

struct FeaturedInBox: HTML {
    let title: String
    let mentions: [FeaturedMention]
    let quotes: [FeaturedQuoteItem]
    let trailingImage: FeaturedBannerImage?

    init(
        title: String,
        mentions: [FeaturedMention],
        quote: String? = nil,
        quoteSourceTitle: String? = nil,
        quoteSourceTarget: String? = nil,
        quotes: [FeaturedQuoteItem] = [],
        trailingImage: FeaturedBannerImage? = nil
    ) {
        self.title = title
        self.mentions = mentions
        self.trailingImage = trailingImage
        
        var resolvedQuotes = quotes
        if let quote {
            resolvedQuotes.append(
                FeaturedQuoteItem(
                    text: quote,
                    sourceTitle: quoteSourceTitle,
                    sourceTarget: quoteSourceTarget
                )
            )
        }
        // A quote attached to a mention stays in the banner selected for that mention.
        for mention in mentions {
            guard let text = mention.quote,
                  !resolvedQuotes.contains(where: { $0.sourceTarget == mention.target }) else { continue }
            resolvedQuotes.append(
                FeaturedQuoteItem(text: text, sourceTitle: mention.title, sourceTarget: mention.target)
            )
        }
        self.quotes = resolvedQuotes
    }

    @MainActor var body: some HTML {
        banner
            .padding()
            .frame(width: .percent(100%))
            .background("var(--bs-secondary-bg)")
            .style(.border, "1px solid var(--bs-border-color)")
            .cornerRadius(8)
    }

    @HTMLBuilder @MainActor private var banner: some HTML {
        if let trailingImage {
            HStack(alignment: .center, spacing: 24) {
                quoteContent(showTitle: true)
                    .class("featured-banner-copy")
                    .style(.flex, "1 1 16rem")
                    .style(.minWidth, "0")

                Image(trailingImage.path, description: trailingImage.description)
                    .class(
                        trailingImage.invertsInDarkMode
                            ? "featured-banner-image featured-banner-image-invert-dark"
                            : "featured-banner-image"
                    )
            }
            .class("featured-banner")
            .style(.flexWrap, "wrap")
            .style(.width, "100%")
        } else {
            quoteContent(showTitle: true)
        }
    }

    @MainActor private func quoteContent(showTitle: Bool) -> some HTML {
        let visibleMentions = mentionsToRender()
        let sharedSubject = sharedSubjectTitle

        return VStack(alignment: .leading, spacing: 6) {
            if showTitle {
                Text(title)
                    .font(.body)
                    .fontWeight(.semibold)
                    .horizontalAlignment(.leading)
                    .foregroundStyle(.primary)
            }

            if let sharedSubject {
                subjectLabel(sharedSubject.text, target: sharedSubject.target)
            }

            if !quotes.isEmpty || !visibleMentions.isEmpty {
                List {
                    ForEach(quotes) { quote in
                        ListItem {
                            VStack(alignment: .leading, spacing: 4) {
                                if sharedSubject == nil, shouldShowSubject(for: quote), let subject = quote.subject {
                                    subjectLabel(subject, target: quote.subjectTarget)
                                }

                                Text("\"\(quote.text)\"")
                                    .font(.body)
                                    .horizontalAlignment(.leading)
                                    .foregroundStyle(.primary)

                                if let sourceTitle = quote.sourceTitle {
                                    if let sourceTarget = quote.sourceTarget {
                                        Link("- \(sourceTitle)", target: sourceTarget)
                                            .font(.body)
                                            .horizontalAlignment(.leading)
                                            .foregroundStyle(.primary)
                                    } else {
                                        Text("- \(sourceTitle)")
                                            .font(.body)
                                            .horizontalAlignment(.leading)
                                            .foregroundStyle(.primary)
                                    }
                                }
                            }
                        }
                    }

                    ForEach(visibleMentions) { mention in
                        ListItem {
                            Link(mention.title, target: mention.target)
                                .foregroundStyle(.primary)
                        }
                    }
                }
                .margin(.bottom, .none)
            }
        }
    }

    /// Ignite's Modal hardcodes "modalLabel". Use its Bootstrap structure with
    /// unique labels and the data API so closing restores focus to the trigger.
    @MainActor func dialog(id: String, subject: String) -> some HTML {
        Section {
            Button("Featured in")
                .attribute("aria-label", "Featured in (\(subject))")
                .attribute("aria-haspopup", "dialog")
                .attribute("aria-controls", id)
                .attribute("data-bs-toggle", "modal")
                .attribute("data-bs-target", "#\(id)")
                .outlinePill()

            Section {
                Section {
                    Section {
                        Section {
                            Text("Featured in (\(subject))")
                                .font(.title3)
                                .class("modal-title", "text-break")
                                .id("\(id)-title")
                            Button("Close")
                                .role(.primary)
                                .class("flex-shrink-0")
                                .attribute("data-bs-dismiss", "modal")
                        }
                        .class("modal-header", "gap-3", "justify-content-between")

                        Section {
                            quoteContent(showTitle: false)
                        }
                        .class("modal-body", "text-break")
                        .attribute("tabindex", "0")
                    }
                    .class("modal-content")
                }
                .class("modal-dialog", "modal-dialog-centered", "modal-dialog-scrollable", "modal-lg")
            }
            .class("modal")
            .id(id)
            .attribute("tabindex", "-1")
            .attribute("aria-labelledby", "\(id)-title")
            .attribute("aria-hidden", "true")
        }
    }

    private var sharedSubjectTitle: (text: String, target: String?)? {
        guard let subject = quotes.first?.subject,
              quotes.allSatisfy({ $0.subject == subject && $0.subjectTarget == quotes.first?.subjectTarget }) else {
            return nil
        }
        return (subject, quotes.first?.subjectTarget)
    }

    @HTMLBuilder @MainActor private func subjectLabel(_ subject: String, target: String?) -> some HTML {
        if let target {
            Link(subject, target: target)
                .font(.body)
                .fontWeight(.semibold)
                .horizontalAlignment(.leading)
                .foregroundStyle(.primary)
        } else {
            Text(subject)
                .font(.body)
                .fontWeight(.semibold)
                .horizontalAlignment(.leading)
                .foregroundStyle(.primary)
        }
    }

    private func shouldShowSubject(for quote: FeaturedQuoteItem) -> Bool {
        guard quote.subject != nil,
              let index = quotes.firstIndex(where: { $0.id == quote.id }) else {
            return false
        }
        if index == 0 {
            return true
        }
        return quotes[index - 1].subject != quote.subject
    }

    private func mentionsToRender() -> [FeaturedMention] {
        let quotedTargets = Set(quotes.compactMap(\.sourceTarget))
        if quotedTargets.isEmpty {
            return mentions
        }
        return mentions.filter { !quotedTargets.contains($0.target) }
    }
}
