import Foundation
import Ignite

struct MyTagPage: TagPage {
    @MainActor var body: some HTML {
        VStack(alignment: .leading, spacing: 16) {
            // Page header
            Section {
                Text("Tag: \(tag.name)")
                    .font(.title1)
                    .fontWeight(.bold)
                    .horizontalAlignment(.leading)
            }
            .padding(.bottom, DesignTokens.Spacing.pageTitleBottom)
            
            // Articles with this tag
            Section {
                if !tag.articles.isEmpty {
                    cardGrid {
                        ForEach(tag.articles) { article in
                            ArticlePreview(for: article)
                                .articlePreviewStyle(HomeArticlePreviewStyle())
                                .width(4)
                        }
                    }
                } else {
                    Text("No blog posts found with the tag \"\(tag.name)\".")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .horizontalAlignment(.center)
                        .padding(.vertical)
                }
            }
            .horizontalAlignment(.leading)
        }
        .horizontalAlignment(.leading)
        .padding(.horizontal)
    }
}
