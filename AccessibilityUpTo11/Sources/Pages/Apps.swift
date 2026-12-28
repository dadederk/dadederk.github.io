import Foundation
import Ignite

struct Apps: StaticPage {
    var title = "Accessible Apps for Apple Platforms"
    var description = "Browse apps, sticker packs, and games designed with accessibility and inclusive user experience in mind."
    var image: URL? { SiteMeta.imageURL(nil) }
    
    @MainActor var body: some HTML {
        VStack(alignment: .leading) {
            // Page heading
            Text("Our Apps")
                .pageHeading()

            Text("Apps, games and sticker packs for Apple devices, built with accessibility in mind from the very beginning.")
                .font(.body)
                .foregroundStyle(.secondary)
                .horizontalAlignment(.leading)
                .padding(.bottom, DesignTokens.Spacing.introductionBottom)

            let appsData = AppsData.loadContent()
            
            // Apps section
            let apps = appsData.apps.filter { $0.category == .app }
            if !apps.isEmpty {
                Section {
                    Text("Apps")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .margin(.bottom, .none)
                        .padding(.bottom, DesignTokens.Spacing.sectionHeadingBottom)
                    
                    cardGrid {
                        ForEach(apps) { app in
                            AppCard(
                                slug: app.slug,
                                title: app.title,
                                subtitle: app.subtitle,
                                description: app.description,
                                nameOrigin: app.nameOrigin,
                                imagePath: app.imagePath,
                                platforms: app.platforms,
                                actions: app.actions
                            )
                            .width(6)
                        }
                    }
                }
                .padding(.bottom, DesignTokens.Spacing.sectionVertical)
            }
            
            // Games section
            let games = appsData.apps.filter { $0.category == .game }
            if !games.isEmpty {
                Section {
                    Text("Games")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .margin(.bottom, .none)
                        .padding(.bottom, DesignTokens.Spacing.sectionHeadingBottom)
                    
                    cardGrid {
                        ForEach(games) { app in
                            AppCard(
                                slug: app.slug,
                                title: app.title,
                                subtitle: app.subtitle,
                                description: app.description,
                                nameOrigin: app.nameOrigin,
                                imagePath: app.imagePath,
                                platforms: app.platforms,
                                actions: app.actions
                            )
                            .width(6)
                        }
                    }
                }
                .padding(.vertical, DesignTokens.Spacing.sectionVertical)
            }
            
            // Sticker Packs section
            let stickerPacks = appsData.apps.filter { $0.category == .stickerPack }
            if !stickerPacks.isEmpty {
                Section {
                    Text("Sticker Packs")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .margin(.bottom, .none)
                        .padding(.bottom, DesignTokens.Spacing.sectionHeadingBottom)
                    
                    cardGrid {
                        ForEach(stickerPacks) { app in
                            AppCard(
                                slug: app.slug,
                                title: app.title,
                                subtitle: app.subtitle,
                                description: app.description,
                                nameOrigin: app.nameOrigin,
                                imagePath: app.imagePath,
                                platforms: app.platforms,
                                actions: app.actions
                            )
                            .width(6)
                        }
                    }
                }
                .padding(.vertical, DesignTokens.Spacing.sectionVertical)
            }
        }
    }
}
