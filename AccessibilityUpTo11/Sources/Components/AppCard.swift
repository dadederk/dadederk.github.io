import Foundation
import Ignite

// App card using shared site card structure and styling.
struct AppCard: HTML {
    let slug: String
    let title: String
    let subtitle: String
    let description: String
    let nameOrigin: String
    let imagePath: String
    let platforms: [String]
    let actions: [ActionItem]
    
    @MainActor var body: some HTML {
        Card {
            VStack(alignment: .leading) {
                Text(description)
                    .font(.body)
                    .padding(.bottom)
                
                Text(nameOrigin)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Section {
                Text {
                    BrandCopy.linkedInlineTitle(title, target: appURLPath(for: slug))
                        .class("stretched-link")
                        .foregroundStyle(.body)
                }
                .font(.title3)
                .margin(.bottom, .none)
            }
            .style(.padding, "var(--bs-card-cap-padding-y) var(--bs-card-cap-padding-x)")
            .frame(width: .percent(100%))
            .background("var(--bs-secondary-bg)")
            .style(.borderBottom, "1px solid var(--bs-border-color)")

            HStack(alignment: .center, spacing: DesignTokens.Spacing.cardInset) {
                Image(decorative: imagePath)
                    .resizable()
                    .aspectRatio(.square, contentMode: .fit)
                    .frame(width: 96, height: 96)
                    .style(.flex, "0 0 auto")

                VStack(alignment: .leading, spacing: 8) {
                    Text(subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)

                    if !platforms.isEmpty {
                        PlatformPillRow(platforms: platforms, appearance: .badge)
                    }
                }
                // Wrap the badges before moving the whole group below the icon.
                .style(.flex, "1 1 14rem")
                .style(.minWidth, "0")
            }
            .padding(DesignTokens.Spacing.cardInset)
            .frame(width: .percent(100%))
            .background("var(--bs-card-bg)")
            .style(.borderBottom, "1px solid var(--bs-border-color)")
            .style(.flexWrap, "wrap")
        } footer: {
            HStack(alignment: .center, spacing: 12) {
                ForEach(actions.filter { isAppStoreLink($0.target) }) { action in
                    AppStoreDownloadBadge(target: action.target, appName: title)
                }

                ForEach(actions.filter { !isAppStoreLink($0.target) }) { action in
                    ActionButton(action: action).link
                        .attribute("aria-label", "\(action.title) (\(title))")
                }
            }
            .style(.flexWrap, "wrap")
        }
        .class("app-card")
        // Let long titles and descriptions shrink with the card at enlarged text sizes.
        .style(.overflowWrap, "anywhere")
    }

    private func isAppStoreLink(_ target: String) -> Bool {
        target.contains("apps.apple.com")
    }
    
    private func appURLPath(for slug: String) -> String {
        "/apps/\(slug)"
    }
}
