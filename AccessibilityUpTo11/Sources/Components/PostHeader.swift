import Foundation
import Ignite

@MainActor
func postTagRow<TagContent: InlineElement>(_ tags: [TagContent], spacing: Int) -> some HTML {
    HStack(spacing: spacing) {
        ForEach(tags) { tag in tag }
    }
    .class("post-tags")
    .style(.flexWrap, "wrap")
}

struct PostHeader<TagContent: InlineElement>: HTML {
    let title: String
    let date: Date
    let author: String?
    let tags: [TagContent]
    var seriesLabel: String?
    var readingEstimate: ReadingEstimate?

    var body: some HTML {
        VStack(alignment: .leading, spacing: 12) {
            if let seriesLabel {
                Text(seriesLabel)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            Text(title)
                .font(.title1)
                .fontWeight(.bold)
                .class("text-break")

            Text(date.formatted(date: .abbreviated, time: .omitted))
                .font(.body)
                .foregroundStyle(.secondary)

            if !tags.isEmpty {
                postTagRow(tags, spacing: 8)
            }

            if author?.isEmpty == false || readingEstimate != nil {
                VStack(alignment: .leading, spacing: 6) {
                    if let author, !author.isEmpty {
                        Text {
                            "By "
                            Link(author, target: "/about")
                        }
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .class("text-break")
                    }

                    if let readingEstimate {
                        Text(readingEstimate.summary)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .horizontalAlignment(.leading)
        .padding(.bottom, 24)
    }
}
