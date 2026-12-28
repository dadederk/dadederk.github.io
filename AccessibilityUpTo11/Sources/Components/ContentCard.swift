import Ignite

/// Home and About show previews under section headings. Archives show the full entry.
struct ContentCard: HTML {
    enum Context {
        case preview, archive
    }

    private let title: String
    private let subtitle: String?
    private let publisher: String?
    private let description: String
    private let imagePath: String?
    private let actions: [ActionButton]
    private let context: Context

    init(item: MoreContentData.ContentItem) {
        title = item.title
        subtitle = item.subtitle
        publisher = item.publisher
        description = item.preview ?? item.description
        imagePath = item.imagePath
        actions = (item.actions ?? []).compactMap { action in
            guard let title = action["title"], let target = action["target"] else { return nil }
            return ActionButton(title: title, target: target, style: action["style"] == "primary" ? .primary : .secondary)
        }
        context = .preview
    }

    init(publication: PublicationItem, context: Context = .preview) {
        title = publication.title
        subtitle = publication.subtitle
        publisher = publication.publisher
        description = context == .preview ? (publication.preview ?? publication.description) : publication.description
        imagePath = publication.imagePath
        actions = publication.actions.map(ActionButton.init(action:))
        self.context = context
    }

    init(talk: TalkItem, context: Context = .preview) {
        title = talk.title
        subtitle = talk.subtitle
        publisher = nil
        description = context == .preview ? (talk.preview ?? talk.description) : talk.description
        imagePath = talk.imagePath
        actions = talk.actions.map(ActionButton.init(action:))
        self.context = context
    }

    init(podcast: PodcastItem, context: Context = .preview) {
        title = podcast.title
        subtitle = podcast.subtitle
        publisher = nil
        description = context == .preview ? (podcast.preview ?? podcast.description) : podcast.description
        imagePath = podcast.imagePath
        actions = podcast.actions.map(ActionButton.init(action:))
        self.context = context
    }

    @MainActor var body: some HTML {
        Card(imageName: imagePath) {
            Text(description)
                .margin(.bottom, .none)
        } header: {
            Text(title)
                .font(context == .preview ? .title3 : .title2)
                .foregroundStyle(.body)
                .margin(.bottom, .none)

            ForEach([subtitle, publisher].compactMap { $0 }.filter { !$0.isEmpty }) { detail in
                Text(detail)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .margin(.top, .small)
                    .margin(.bottom, .none)
            }
        } footer: {
            actionRow {
                ForEach(actions) { action in
                    action.link.attribute("aria-label", "\(action.title) (\(title))")
                }
            }
        }
        .class("text-break", "content-card")
    }
}
