import Ignite

extension Text {
    // Keep the heading directly inside VStack so Ignite can reset its default margin.
    @MainActor func pageHeading(breakLongWords: Bool = false) -> some HTML {
        self.font(.title1)
            .fontWeight(.bold)
            .class(breakLongWords ? "text-break" : nil)
            .horizontalAlignment(.leading)
            .padding(.bottom, DesignTokens.Spacing.pageTitleBottom)
    }
}

@MainActor func headingRow(@HTMLBuilder content: () -> some HTML) -> some HTML {
    HStack(alignment: .bottom, items: content)
        .style(.flexWrap, "wrap")
        .style(.gap, DesignTokens.Spacing.headingGap)
        .padding(.bottom, DesignTokens.Spacing.sectionHeadingBottom)
}

@MainActor func actionRow(@HTMLBuilder content: () -> some HTML) -> some HTML {
    HStack(alignment: .center, spacing: DesignTokens.Spacing.actionGap, items: content)
        .class("action-row")
        .style(.flexWrap, "wrap")
}

/// Exact spacing uses row-gap. The default grid also adds a gutter above the first row.
@MainActor func cardGrid(@HTMLBuilder items: () -> some BodyElement) -> some HTML {
    Grid(alignment: .topLeading, spacing: DesignTokens.Spacing.cardRowGap, items: items)
        .class("gx-3", "card-grid")
}
