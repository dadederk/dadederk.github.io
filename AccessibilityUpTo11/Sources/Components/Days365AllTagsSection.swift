import Foundation
import Ignite

/// Shared browse-by-tag section for #365DaysIOSAccessibility pages.
struct Days365AllTagsSection: HTML {
    @MainActor var body: some HTML {
        let allTags = Days365Loader.allTags().filter(Days365Loader.isNavigationTag)

        if !allTags.isEmpty {
            Section {
                Text("All Tags")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .padding(.bottom)

                HStack(spacing: .small) {
                    ForEach(allTags) { tagName in
                        Link(target: Days365Loader.tagPath(for: tagName)) {
                            Badge(tagName)
                                .role(.primary)
                        }
                        .relationship(.tag)
                    }
                }
                .class("topic-cloud")
                .style(.flexWrap, "wrap")
            }
            .padding(.top)
            .border(.gray, edges: .top)
            .margin(.top, 8)
        }
    }
}
