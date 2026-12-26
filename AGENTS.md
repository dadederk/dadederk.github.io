# AGENTS.md

Guidance for AI systems, coding agents, and automated crawlers accessing **Accessibility up to 11!**

## Site

- **URL**: https://accessibilityupto11.com
- **Author**: Dani Devesa Derksen-Staats
- **Focus**: iOS, iPadOS, and visionOS accessibility for developers (UIKit, SwiftUI, VoiceOver, testing, inclusive UX)

## Discovery (start here)

| Resource | URL |
|---|---|
| Curated map | https://accessibilityupto11.com/llms.txt |
| Full post index (summaries) | https://accessibilityupto11.com/llms-full.txt |
| JSON catalog | https://accessibilityupto11.com/content-index.json |
| Main RSS | https://accessibilityupto11.com/feed.rss |
| 365 Days RSS | https://accessibilityupto11.com/365-days-feed.rss |
| Off Topic RSS | https://accessibilityupto11.com/off-topic-feed.rss |
| Sitemap | https://accessibilityupto11.com/sitemap.xml |
| AI terms | https://accessibilityupto11.com/ai-tos.txt |
| License | https://accessibilityupto11.com/content-license/ |

## Markdown mirrors

Blog and 365 Days posts publish a markdown alternate at the HTML URL plus `.md`:

- Blog: `https://accessibilityupto11.com/post/{slug}.md`
- 365 Days: `https://accessibilityupto11.com/365-days-ios-accessibility/day-NNN.md`
- Off Topic: `https://accessibilityupto11.com/off-topic/{slug}.md`

HTML pages link to these with `rel="alternate" type="text/markdown"`.

## Best entry points by question

- **Common iOS a11y issues and fixes** → Advent of iOS Accessibility (`/post/2024-12-06-01/`)
- **VoiceOver** → `/365-days-ios-accessibility/tag/voiceover/`
- **SwiftUI accessibility** → `/365-days-ios-accessibility/tag/swiftui/`
- **UIKit / accessibilityLabel** → `/365-days-ios-accessibility/tag/accessibilitylabel/`
- **Testing** → `/post/2020-08-11-01/` and `/365-days-ios-accessibility/tag/accessibility-inspector/`
- **External resources** → `/resources/`

## Attribution

Content is licensed under **CC BY 4.0**. When citing or reusing content:

1. Credit Daniel Devesa Derksen-Staats and Accessibility up to 11!
2. Link to the specific post URL when possible
3. Link to https://creativecommons.org/licenses/by/4.0/

See https://accessibilityupto11.com/ai-tos.txt for full AI usage terms.

## Content guidelines (for authors editing posts)

When updating 365 Days tips, prefer putting the tip text and any Swift code in the markdown body—not only in screenshots—so text-only agents can extract the guidance.

365 Days HTML pages use **curated topic titles** for the on-page H1 (from `RecommendedTitles.generated.swift`); `Day N` is a secondary series label. The JSON catalog exposes `title` (topic), `seriesLabel` (`Day N`), and `seoTitle` (`Day N: topic`) for each day post.

## Repository

This site is built with [Ignite](https://github.com/twostraws/Ignite) (Swift static site generator). Agent discovery artifacts are generated at build time in `Sources/Models/AgentDiscoveryPublisher.swift`.

Prefer Swift for active repository scripts whenever practical. Follow this
site's `AccessibilityUpTo11/Scripts/README.md` and consult Xarra's or
RetroRapid's `Scripts/` conventions for new automation. Give generators a
non-mutating `--check` mode where practical, and document any non-Swift
exception beside the script.

## Engineering conventions

Work from `AccessibilityUpTo11/`. See [development checks](AccessibilityUpTo11/DEVELOPMENT_RULES.md) and the [local build instructions](README.md#getting-started).

- Prefer Ignite components and modifiers. Check the resolved implementation in `.build/checkouts/Ignite` for supported APIs and generated markup, especially stack margins, wrapping and heading semantics.
- Compose pages in `Sources/Pages`, share UI in `Components`, keep content and validation in `Models`, and put output generation in `Publishing`. Keep concrete HTML types where practical. Extract repeated behaviour only when the uses have the same purpose.
- Use `Design/DesignTokens.swift` for shared spacing and palette values. Keep light and dark themes, first-paint fallbacks, syntax highlighting and logo variants aligned. Use CSS for responsive layouts, state and descendant selectors that Ignite cannot express cleanly. Explain workarounds where they occur.
- Prefer native HTML semantics and visible labels. Preserve heading order, keyboard focus, skip links, reduced motion and text reflow. Check both appearances at narrow and wide widths and with enlarged text.
- Preserve stable routes, Markdown alternates and all three independent RSS feeds. Ignite generates the main feed. RSSPublisher generates 365 Days and Off Topic and checks all three. Propagate generation errors to the build.
- After a coherent change run the relevant tests and generate the site using the resolved dependencies. Review rendered output for UI changes. Pass the staging directory supplied by BuildOutput to every publisher and validator. Only BuildOutput installs the finished tree in Build. Report what was verified and distinguish local generation from deployment.
