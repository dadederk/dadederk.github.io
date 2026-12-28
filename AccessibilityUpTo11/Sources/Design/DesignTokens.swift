enum DesignTokens {
    // Match Ignite's integer padding and stack spacing in CSS pixels.
    enum Spacing {
        static let pageGutter = 20
        static let pageTop = 10
        static let pageBottom = 20
        static let articleGutter = 12
        static let postBannerGap = 24
        static let pageTitleBottom = 10
        static let introductionBottom = 8
        static let sectionHeadingBottom = 8
        static let sectionVertical = 16
        static let cardInset = 16
        static let cardRowGap = 16
        static let headingGap = "0.5rem"
        static let actionGap = 12
        static let wrappedActionRowGap = 16
    }

    enum Palette {
        static let cream = "#F9F2E8"
        static let charcoal = "#262626"
        static let paper = "#FFFFFF"
        static let ink = "#000000"
        static let darkPanel = "#2D2D2D"
        static let darkCanvas = "#1A1A1A"
    }

    // Both the initial media-query fallback and Ignite's selected theme use these paints.
    static let stylesheet = """
    :root {
        --site-wrapped-action-gap: \(Spacing.wrappedActionRowGap)px;
        --site-cream: \(Palette.cream);
        --site-charcoal: \(Palette.charcoal);
        --site-paper: \(Palette.paper);
        --site-ink: \(Palette.ink);
        --site-dark-panel: \(Palette.darkPanel);
        --site-dark-canvas: \(Palette.darkCanvas);
        --site-dark-control-text: #333333;
        --site-dark-hover: #E8D4B7;
    }
    """
}
