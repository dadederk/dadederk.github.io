# Accessibility Up to 11

[![Swift for Swifts](https://img.shields.io/badge/SWIFT-FOR%20SWIFTS-F6AF41?style=flat&labelColor=476B64&logo=swift&logoColor=F6AF41)](https://swiftforswifts.org)

<p align="center">
    <img src="AccessibilityUpTo11/Assets/Images/Site/Global/LogoShare.png" alt="Accessibility Up to 11 logo" />
</p>

**Accessibility Up to 11** is my personal blog and website focused on digital accessibility, iOS development, and creating inclusive mobile experiences. The site is built using Swift and the [Ignite](https://github.com/twostraws/Ignite) static site generator framework.

## About This Repository

This repository contains the source code for my personal blog, which covers topics including:

- iOS accessibility development
- Mobile app accessibility best practices
- Digital accessibility advocacy
- Swift programming for inclusive design
- WWDC accessibility sessions and insights
- Accessibility testing and implementation

While this is my personal blog, the repository is public to:
- Allow others to learn from the implementation
- Enable community feedback and issue reporting
- Share accessibility-focused code examples
- Demonstrate Ignite framework usage for personal websites

## Getting Started

From the repository root, with Swift, ImageMagick, WebP tools and `zip` installed, run

```bash
cd AccessibilityUpTo11
swift test --force-resolved-versions
swift run --force-resolved-versions AccessibilityUpTo11 build
```

With the Ignite CLI installed, use `ignite run --preview` from the package directory for local preview. See [development checks](AccessibilityUpTo11/DEVELOPMENT_RULES.md) for visual and feed verification.

The site build creates `Build/Downloads/xarra-press-kit.zip` and `Build/Downloads/retrorapid-press-kit.zip` from each press page’s original media and the extra files listed in `archiveExtras`. Update the source media and the relevant README in `Assets/Downloads/XarraPressKit/` or `Assets/Downloads/RetroRapidPressKit/`. Keep the ZIPs out of `Assets`.

### Rebuilding during preview

Run the build command again from the package directory while Ignite serves `Build/`. Each run generates the site under its own `.build/site-<UUID>/` directory. Image optimisation, feeds, sitemaps, discovery files, universal links and validation all use that directory. On success the complete tree replaces `Build/` in one filesystem operation. A failed build leaves the previous site available.

The Swift publisher uses a small C wrapper in `Sources/CBuildOutput` for atomic directory exchange on macOS and Linux. Keep `.build/` and `Build/` on the same filesystem. A filesystem that cannot exchange directories will report an installation error and retain the previous site. Overlapping successful builds publish in completion order.

## Card previews

Use an optional single-line `preview` in the Markdown front matter for blog posts,
365 Days tips, Off Topic posts, publications, talks and podcasts. Featured apps
can supply the same field in their JSON for Home. A question can work well here.

```yaml
preview: How do you play a racing game without seeing the road?
```

Keep it short enough to read at a glance. Cards show the full preview when
provided. Without it, they use the existing excerpt or description. The
separate Off Topic `excerpt` still controls the social summary, and publication,
talk and podcast archives keep the full description.

For an older appearance that should follow the existing cards, add
`appendToArchive: true` to its `MoreContentData` front matter. Home and About
show regular entries first. Both groups sort by date, newest first. Use
`type: podcast` for interviews, including videos published in newsletters.
To swap a temporary cover for custom artwork, update `imagePath` and
`imageDescription` in the same file.

The archive uses the [CodeNewbie podcast cover](https://pbcdn1.podbean.com/imglogo/dir-logo/218644/218644.png),
[Appt social card](https://appt.org/en/img/social-card.png) and
[axe-con 2024 artwork](https://www.deque.com/wp-content/uploads/2024/02/2024-axe-wrap-blog-1.png)
to identify the corresponding show, publisher and event. These belong to their
respective owners and are excluded from the site's content licence.

## Content License

All blog posts, articles, and written content in this repository represent my personal views and experiences and are licensed under **Creative Commons Attribution 4.0 International (CC BY 4.0)**.

**Content Usage (CC BY 4.0):**
- ✅ You may copy, share, adapt, remix, and republish content
- ✅ Commercial use is allowed
- ✅ Attribution is required (author + source + license + modification notice when applicable)
- ✅ Please link back to the original article when possible

**Code Usage:**
- ✅ Feel free to use and modify the Swift code
- ✅ Adapt components and layouts for your own projects
- ✅ Submit issues and pull requests for improvements

## About the Author

This blog is maintained by [Dani Devesa Derksen-Staats](https://github.com/dadederk) and focuses on making digital experiences more accessible and inclusive. The content reflects personal experiences, learnings, and advocacy in the accessibility space.

## Credits

This website is built using the [Ignite](https://github.com/twostraws/Ignite) static site generator, created by [Paul Hudson](https://twitter.com/twostraws) and the Ignite community. Ignite is available under the MIT license.

Special thanks to:
- The Ignite framework contributors
- The accessibility community for being so inspiring and for your feedback
- Apple's accessibility team for their continued work and improvements

## License

**Code:** MIT License (`AccessibilityUpTo11/LICENSE`) - Feel free to use and modify the Swift code for your own projects.

**Content:** Creative Commons Attribution 4.0 International (CC BY 4.0) - https://creativecommons.org/licenses/by/4.0/
