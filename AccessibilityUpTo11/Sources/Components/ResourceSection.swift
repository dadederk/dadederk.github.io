import Ignite

struct ResourceSection: HTML {
    let section: ResourceSectionData

    @MainActor var body: some HTML {
        Section {
            Text(section.title)
                .font(.title2)
                .fontWeight(.bold)
                .class("text-break")
                .margin(.bottom, .none)
                .padding(.bottom, DesignTokens.Spacing.sectionHeadingBottom)

            Section {
                ForEach(section.subsections) { subsection in
                    ResourceSubsection(subsection: subsection)
                }
            }
            .class("resource-groups", "gap-3")
        }
        .padding(.bottom, DesignTokens.Spacing.sectionVertical)
    }
}

private struct ResourceSubsection: HTML {
    let subsection: ResourceSubsectionData

    @MainActor var body: some HTML {
        Section {
            Text(subsection.title)
                .font(.title3)
                .fontWeight(.semibold)
                .class("text-break", "mb-2")

            List(subsection.items) { item in
                ResourceCard(item: item)
            }
            // Preserve list semantics in Safari when removing the bullets.
            .attribute("role", "list")
            .class("resource-list", "list-unstyled", "mb-0", "gap-2", "gap-md-3", "flex-grow-1")
        }
        .class("d-flex", "flex-column")
        .style(.gridColumn, subsection.items.count > 1 ? "1 / -1" : "auto")
    }
}

private struct ResourceCard: HTML {
    let item: ResourceItem

    @MainActor var body: some HTML {
        Card {
            if let path = item.imagePath {
                Image(decorative: path)
            }
            Section {
                Text {
                    Link(item.title, target: item.url)
                        .class("stretched-link")
                        .foregroundStyle(.body)
                }
                .font(.title4)
                .class("mb-1")

                if !item.credit.isEmpty {
                    Text(markdown: item.credit)
                        .foregroundStyle(.secondary)
                        .margin(.bottom, .none)
                }
                if !item.detail.isEmpty {
                    Text(markdown: item.detail)
                        .class("mt-1", "mb-0")
                }
            }
        }
        .class("resource-card", "h-100")
    }
}
