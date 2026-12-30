import Foundation
import Ignite

// MARK: - Apps JSON Content Loader

struct AppsJSONLoader {
    /// Set to `1` while building a local preview to include apps whose JSON has
    /// `isPublished` set to `false`.
    static let includeUnpublishedAppsEnvironmentKey = "A11Y11_INCLUDE_UNPUBLISHED_APPS"
    
    static func loadAppsContent(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> AppsData {
        let includesUnpublishedApps = environment[
            includeUnpublishedAppsEnvironmentKey
        ] == "1"
        let apps = loadApps().filter { app in
            app.isPublished || includesUnpublishedApps
        }
        return AppsData(apps: apps)
    }
    
    private static func loadApps() -> [AppItem] {
        guard let appsURL = getAppsURL() else { return [] }
        
        do {
            let fileManager = FileManager.default
            let files = try fileManager.contentsOfDirectory(at: appsURL, includingPropertiesForKeys: nil)
            
            var apps: [AppItem] = []
            
            for file in files where file.pathExtension == "json" {
                do {
                    let data = try Data(contentsOf: file)
                    let decoder = JSONDecoder()
                    let appData = try decoder.decode(AppItemJSON.self, from: data)
                    apps.append(appData.toAppItem())
                } catch {
                    print("Error loading app content from \(file): \(error)")
                }
            }
            
            return apps.sorted { $0.order < $1.order }
        } catch {
            print("Error loading apps content from \(appsURL): \(error)")
            return []
        }
    }
    
    private static func getAppsURL() -> URL? {
        let currentPath = FileManager.default.currentDirectoryPath
        
        let possiblePaths = [
            "\(currentPath)/AppsData",
            "\(currentPath)/AccessibilityUpTo11/AppsData",
            "AppsData",
            "AccessibilityUpTo11/AppsData"
        ]
        
        var isDirectory: ObjCBool = false
        
        for path in possiblePaths {
            let url = URL(fileURLWithPath: path)
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue {
                return url
            }
        }
        
        print("Warning: Could not find AppsData directory. Tried paths: \(possiblePaths)")
        return nil
    }
}

// MARK: - JSON Decoding Models

private struct AppItemJSON: Codable {
    let isPublished: Bool?
    let slug: String?
    let title: String
    let legalContentDirectory: String?
    let subtitle: String
    let description: String
    let preview: String?
    let nameOrigin: String
    let imagePath: String
    let imageDescription: String
    let platforms: [String]
    let actions: [ActionItem]
    let featuredIn: [FeaturedMentionJSON]?
    let featuredQuote: String?
    let featuredQuoteSourceTitle: String?
    let featuredQuoteSourceTarget: String?
    let customerQuotes: [CustomerQuoteJSON]?
    let featureGroups: [FeatureGroupJSON]
    let features: [FeatureItemJSON]? // Optional for backward compatibility
    let accessibility: String?
    let whySection: String?
    let communityOffer: AppCommunityOffer?
    let supportText: String?
    let contactEmail: String?
    let order: Int?
    let category: String? // Optional for backward compatibility
    
    func toAppItem() -> AppItem {
        // Convert feature groups
        let groups = featureGroups.map { group in
            FeatureGroup(
                title: group.title,
                features: group.features.map { feature in
                    FeatureItem(
                        title: feature.title,
                        description: feature.description,
                        imagePath: feature.imagePath,
                        imageDescription: feature.imageDescription
                    )
                }
            )
        }
        
        // Convert flat features if available (for backward compatibility)
        let flatFeatures = (features ?? []).map { feature in
            FeatureItem(
                title: feature.title,
                description: feature.description,
                imagePath: feature.imagePath,
                imageDescription: feature.imageDescription
            )
        }
        
        // Parse category with fallback to .app
        let appCategory: AppCategory = {
            guard let categoryString = category else { return .app }
            return AppCategory(rawValue: categoryString) ?? .app
        }()
        
        return AppItem(
            isPublished: isPublished ?? true,
            slug: slug,
            title: title,
            legalContentDirectory: legalContentDirectory,
            subtitle: subtitle,
            description: description,
            preview: preview,
            nameOrigin: nameOrigin,
            imagePath: imagePath,
            imageDescription: imageDescription,
            platforms: platforms,
            actions: actions,
            featuredIn: (featuredIn ?? []).map { mention in
                FeaturedMention(
                    title: mention.title,
                    target: mention.target,
                    quote: mention.quote
                )
            },
            featuredQuote: featuredQuote,
            featuredQuoteSourceTitle: featuredQuoteSourceTitle,
            featuredQuoteSourceTarget: featuredQuoteSourceTarget,
            customerQuotes: (customerQuotes ?? []).map { quote in
                FeaturedQuoteItem(
                    text: quote.text,
                    sourceTitle: quote.sourceTitle,
                    sourceTarget: quote.sourceTarget
                )
            },
            featureGroups: groups,
            features: flatFeatures,
            accessibility: accessibility,
            whySection: whySection,
            communityOffer: communityOffer,
            supportText: supportText ?? "Need help or have questions about \(title)? We're here to help!",
            contactEmail: contactEmail ?? "hello@accessibilityUpTo11.com",
            order: order ?? 999,
            category: appCategory
        )
    }
}

private struct FeaturedMentionJSON: Codable {
    let title: String
    let target: String
    let quote: String?
}

private struct CustomerQuoteJSON: Codable {
    let text: String
    let sourceTitle: String?
    let sourceTarget: String?
}

private struct FeatureGroupJSON: Codable {
    let title: String
    let features: [FeatureItemJSON]
}

private struct FeatureItemJSON: Codable {
    let title: String
    let description: String
    let imagePath: String?
    let imageDescription: String?
}
