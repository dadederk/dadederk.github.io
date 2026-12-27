import Foundation
import Ignite

struct LogoNavBar: HTML {
    let pagePath: String
    
    @MainActor var body: some HTML {
        NavigationBar {
            navLink("Blog", path: "/blog")
            navLink("#365DaysIOSAccessibility", path: "/365-days-ios-accessibility")
            navLink("Apps", path: "/apps")
            navLink("About", path: "/about")
            navLink("Resources", path: "/resources")
            Link("RSS", target: "/feed.rss")
        } logo: {
            ThemeAdaptiveLogo()
            BrandCopy.inlineTitle("Accessibility up to 11!")
                .font(.title5)
                .fontWeight(.bold)
                .class("site-title-text")
                .attribute("aria-label", "Accessibility up to 11!")
        }
        .navigationItemAlignment(.trailing)
        .padding(.horizontal)
        .style(.backgroundColor, "var(--bs-secondary-bg)")
        .border(.darkGray, edges: [.bottom])
        .ignorePageGutters()
    }
    
    @MainActor func navLink(_ title: String, path: String) -> Link {
        var link = Link(title, target: path)
        if path == parentSectionPath {
            // NavigationBar needs a concrete Link. Ignite handles exact pages itself.
            link.attributes = link.class("active").aria(.current, "location").attributes
        }
        return link
    }

    private var parentSectionPath: String? {
        let parts = pagePath.split(separator: "/")
        guard let first = parts.first else { return nil }
        switch first {
        case "off-topic": return "/about"
        case "post", "tags": return "/blog"
        default: return parts.count > 1 ? "/\(first)" : nil
        }
    }
}
