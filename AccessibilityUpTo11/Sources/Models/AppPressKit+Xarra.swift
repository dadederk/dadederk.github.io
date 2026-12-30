extension AppPressKit {
    private static let xarraPage = "/apps/xarra/"
    private static let xarraStoreURL = "https://apps.apple.com/us/app/xarra/id6759402266"

    static let xarra = AppPressKit(
        appSlug: "xarra",
        tagline: "Listen to an article, book or document just like an audiobook. Xarra highlights each line as it reads aloud.",
        productURL: xarraPage,
        storeURL: xarraStoreURL,
        headerIconPath: "/Images/Site/Apps/Xarra/Press/xarra-icon-1024.png",
        archive: AppPressDownload(
            title: "Download press kit (ZIP)",
            path: "/Downloads/xarra-press-kit.zip",
            filename: "xarra-press-kit.zip"
        ),
        contactActionTitle: "Contact Dani",
        actions: [
            AppPressAction(title: "Resumen en español", target: "#resumen-es")
        ],
        facts: [
            AppPressFact("Price", "Free to download. Premium costs US $1.99/month, $9.99/year or $29.99 for lifetime access. Regional pricing applies."),
            AppPressFact("Platforms", "iPhone (including iPhone Duo), iPad, Mac, Apple Vision Pro, CarPlay and HomeView. OS 26.0 or later."),
            AppPressFact(
                "Availability",
                value: AppPressParagraph(fragments: [
                    .text("Available on the "),
                    .link(title: "App Store", target: xarraStoreURL),
                    .text(" since March 2026.")
                ])
            ),
            AppPressFact(
                "Developer",
                value: AppPressParagraph(fragments: [
                    .link(title: "Dani Devesa Derksen-Staats", target: "/about/"),
                    .text(", independent developer and accessibility specialist.")
                ])
            ),
            AppPressFact("Privacy", "No account, ads, analytics or tracking. Optional private iCloud sync."),
            AppPressFact(
                "Giving back",
                value: AppPressParagraph(fragments: [
                    .text("10% of subscription proceeds go to "),
                    .link(title: "AMMEC", target: "https://www.ammec.org/"),
                    .text(", a Valencian nonprofit supporting people with physical disabilities and their families.")
                ])
            )
        ],
        recognitionTitle: "Awards & coverage",
        recognitionBanner: XarraRecognition.bannerImage,
        about: AppPressAbout(
            oneSentence: nil,
            inBrief: [
                AppPressParagraph(fragments: [
                    .link(title: "Xarra", target: xarraPage),
                    .text(" lets you read along, listen hands-free or switch between the two without losing your place.")
                ]),
                AppPressParagraph("Import a PDF, EPUB, Markdown file, DAISY publication, web article or your own writing. Choose from Apple’s voices, adjust the reading speed and follow the text with synchronised line and word highlighting. Your library and reading progress can sync across devices through iCloud.")
            ],
            storyTitle: "Why I built Xarra",
            storyAttribution: "Dani Devesa Derksen-Staats, creator of Xarra",
            story: [
                AppPressParagraph("I built Xarra because I was finding it harder to get through long pieces of text, especially on a screen. Listening while reading helped me stay with it. Seeing the current line and each spoken word highlighted helped even more."),
                AppPressParagraph("I read more, understand better and go back less often. And I can keep going on a walk or while doing chores."),
                AppPressParagraph("From the start, accessibility was at the heart of Xarra. I wanted to build something that would let people read in whatever way works best for them.")
            ]
        ),
        demoVideo: AppPressVideo(
            title: "Demo video",
            description: "A one-minute overview of Xarra.",
            youTubeID: "-fBbvx9dTus",
            watchURL: "https://youtu.be/-fBbvx9dTus"
        ),
        features: [
            AppPressFeature(title: "Import content", description: "Import PDF, EPUB, Markdown, DAISY, plain text, and other documents; share from another app, paste text, add a URL, or browse Project Gutenberg."),
            AppPressFeature(title: "Follow the text", description: "Synchronised line highlighting keeps audio and text together. Spoken words can be underlined, highlighted with a background, or left unmarked."),
            AppPressFeature(title: "Made for Apple devices", description: "Read and listen on iPhone (including iPhone Duo), iPad, Mac and Apple Vision Pro. Listen through CarPlay and HomeView using your paired iPhone."),
            AppPressFeature(title: "Widgets and system integration", description: "See, resume, or start documents from widgets. On supported systems, search with Siri, discover documents in Spotlight, or use Shortcuts to control playback."),
            AppPressFeature(title: "Continue across devices", description: "Your library and listening position can sync through your private iCloud account."),
            AppPressFeature(title: "Lightweight and private", description: "A small app download using Apple's on-device voices. No Xarra account, ads, analytics, or trackers; downloaded content works offline."),
            AppPressFeature(title: "Accessible interaction", description: "Supports VoiceOver, Voice Control, Switch Control, Full Keyboard Access, Dynamic Type (including all larger accessibility text sizes), and other system accessibility settings."),
            AppPressFeature(title: "Smarter listening", description: "On supported devices, Apple Intelligence can summarise content, suggest tags and categories, and turn code blocks into natural, audio-friendly explanations.")
        ],
        screenshots: AppPressMediaSection(
            title: "Screenshots",
            intro: [
                AppPressParagraph(fragments: [
                    .text("Screenshots, photos, icons, and artwork may be used for editorial coverage of Xarra. Please credit Xarra / Dani Devesa Derksen-Staats for the photos, screenshots, and Xarra artwork, GAAD Foundation for the Gaadys mark, and "),
                    .link(title: "Raúl Gil", target: "https://raul-gil.com/"),
                    .text(" for the app icon. Full-resolution files are in the "),
                    .link(title: "downloadable press kit", target: "/Downloads/xarra-press-kit.zip"),
                    .text(".")
                ])
            ],
            root: "/Images/Site/Apps/Xarra/Press/",
            kind: "screenshot",
            items: [
                AppPressMedia(filename: "iphone-reading.png", title: "Read and listen", details: "iPhone · 1206 × 2622 px", alt: "Xarra on iPhone reading a welcome document with the current line highlighted and playback controls below."),
                AppPressMedia(filename: "iphone-word-highlighting.png", title: "Word highlighting", details: "iPhone · 1206 × 2622 px", alt: "Xarra on iPhone in Dark Mode with synchronized line and word highlighting during playback."),
                AppPressMedia(filename: "iphone-share-import.png", title: "Share into Xarra", details: "iPhone · 1206 × 2622 px", alt: "Xarra's share extension on iPhone confirming content is ready to finish importing in the app."),
                AppPressMedia(filename: "ipad-import-sources.png", title: "Import sources", details: "iPad · 2752 × 2064 px", alt: "Xarra on iPad with the Add menu open beside a readable document, showing text, URL, document, and Gutenberg import options."),
                AppPressMedia(filename: "ipad-accessibility.png", title: "Larger text and VoiceOver", details: "iPad · 2752 × 2064 px", alt: "Xarra on iPad with enlarged document text and a visible VoiceOver focus outline."),
                AppPressMedia(filename: "mac-voices.png", title: "Voice preferences", details: "Mac · 2160 × 1456 px", alt: "Xarra on Mac showing voice settings and preferred voices for several languages."),
                AppPressMedia(filename: "mac-audio-friendly-code.png", title: "Code made listenable", details: "Mac · 2160 × 1456 px", alt: "Xarra on Mac showing an edit window with a Swift code block and a plain-language audio explanation."),
                AppPressMedia(filename: "vision-reading-room.jpeg", title: "Spatial reading", details: "Apple Vision Pro · 3840 × 2160 px", alt: "Xarra's reading window on Apple Vision Pro in a room, with a library sidebar, transcript, and playback controls."),
                AppPressMedia(filename: "vision-focus-mode.jpeg", title: "Focus Mode", details: "Apple Vision Pro · 3840 × 2160 px", alt: "Xarra on Apple Vision Pro in Focus Mode, showing one enlarged line with the current word highlighted and playback controls below.")
            ],
            columnWidth: 4
        ),
        icons: AppPressIconSection(
            intro: [
                AppPressParagraph(fragments: [
                    .text("Designed by illustrator "),
                    .link(title: "Raúl Gil", target: "https://raul-gil.com/"),
                    .text(".")
                ])
            ],
            downloads: [
                AppPressDownload(title: "Download 1024 × 1024 PNG", path: "/Images/Site/Apps/Xarra/Press/xarra-icon-1024.png", filename: "xarra-icon-1024.png"),
                AppPressDownload(title: "Download 512 × 512 PNG", path: "/Images/Site/Apps/Xarra/Press/xarra-icon-512.png", filename: "xarra-icon-512.png"),
                AppPressDownload(title: "Download 256 × 256 PNG", path: "/Images/Site/Apps/Xarra/Press/xarra-icon-256.png", filename: "xarra-icon-256.png")
            ]
        ),
        developer: AppPressDeveloper(
            bio: [
                AppPressParagraph(fragments: [
                    .link(title: "Dani Devesa Derksen-Staats", target: "/about/"),
                    .text(" is an accessibility specialist and independent developer from Xàbia, Spain, based in London.")
                ]),
                AppPressParagraph(fragments: [
                    .text("He currently works at Yoto and has previously worked at Apple (as a contractor), Spotify and the BBC. He writes Accessibility up to 11! and is the author of "),
                    .link(title: "Developing Accessible iOS Apps", target: "https://www.springerprofessional.de/en/developing-accessible-ios-apps/17490934"),
                    .text(".")
                ])
            ],
            links: [],
            contactTitle: nil,
            photos: [
                AppPressPhoto(
                    path: "/Images/Site/Apps/Xarra/Press/dani-with-xarra-hammersmith-bridge.jpg",
                    fullResolutionPath: "/Images/Site/Apps/Xarra/Press/dani-with-xarra-hammersmith-bridge-full-resolution.jpg",
                    filename: "dani-with-xarra-hammersmith-bridge-full-resolution.jpg",
                    alt: "Dani smiling while holding an iPhone showing Xarra, with Hammersmith Bridge behind him.",
                    caption: "Dani with Xarra near Hammersmith Bridge, London."
                ),
                AppPressPhoto(
                    path: "/Images/Site/Apps/Xarra/Press/dani-with-xarra-gaady-san-francisco.jpg",
                    fullResolutionPath: "/Images/Site/Apps/Xarra/Press/dani-with-xarra-gaady-san-francisco-full-resolution.jpg",
                    filename: "dani-with-xarra-gaady-san-francisco-full-resolution.jpg",
                    alt: "Dani smiles and holds up Xarra’s glass Gaady trophy with the Golden Gate Bridge behind him.",
                    caption: "Dani with Xarra’s 2026 Gaady Award in San Francisco."
                )
            ]
        ),
        additionalMediaSections: [
            AppPressMediaSection(
                title: "Product photos",
                intro: [],
                root: "/Images/Site/Apps/Xarra/Press/",
                kind: "photo",
                items: [
                    AppPressMedia(filename: "xarra-thames-path-wide.jpg", title: "Listening on the Thames Path", details: nil, alt: "A hand holds an iPhone displaying Xarra's reader beside the River Thames, with the riverbank and path behind it."),
                    AppPressMedia(filename: "xarra-thames-path-dark-mode.jpg", title: "Reading in Dark Mode", details: nil, alt: "A hand holds an iPhone showing Xarra's reader in Dark Mode, with a highlighted word and playback controls open."),
                    AppPressMedia(filename: "xarra-thames-path-airpods.jpg", title: "Xarra and AirPods", details: nil, alt: "An iPhone displaying Xarra's reader lies beside an orange AirPods case on stone paving.")
                ],
                columnWidth: 4
            ),
            AppPressMediaSection(
                title: "Xarra! artwork",
                intro: [],
                root: "/Images/Site/Apps/Xarra/Press/",
                kind: "artwork",
                items: [
                    AppPressMedia(filename: "xarra-2-0-app-store-event-card.png", title: "Library and reader", details: nil, alt: "Composite artwork showing an iPhone with Xarra's library in Dark Mode and another with the reader in light mode, against curved blue, cream, coral, and navy shapes."),
                    AppPressMedia(filename: "xarra-gaady-award-2026-card.png", title: "2026 Gaady Award winner", details: nil, alt: "Xarra's library and reader on two iPhones beside a badge reading '2026', the official Gaadys logo, 'Winner', and 'Xarra', against flowing blue, cream, coral, and navy bands.")
                ],
                columnWidth: 6
            )
        ],
        localizedSummary: AppPressLocalizedSummary(
            id: "resumen-es",
            title: "Resumen para medios en español",
            language: "es",
            paragraphs: [
                AppPressParagraph(fragments: [
                    .link(title: "Xarra", target: xarraPage),
                    .text(" te permite escuchar artículos, libros y documentos como si fueran audiolibros. Está disponible para iPhone, iPad, Mac y Apple Vision Pro. También puedes escuchar tus textos con CarPlay y HomeView. La ha creado "),
                    .link(title: "Dani Devesa Derksen-Staats", target: "/about/"),
                    .text(", desarrollador independiente de Xàbia, en la Marina Alta, afincado en Londres. El nombre de la app viene de una palabra valenciana/catalana que significa «charlar» o «hablar».")
                ], language: "es"),
                AppPressParagraph("Puedes leer, escuchar o combinar ambas cosas, con resaltado sincronizado de líneas y, si lo prefieres, de palabras para seguir mejor el texto. Permite importar PDF, EPUB, Markdown, publicaciones DAISY, enlaces y texto; navegar por capítulos; y continuar en otros dispositivos mediante iCloud.", language: "es"),
                AppPressParagraph("Los widgets permiten ver, reanudar o empezar documentos de un vistazo. En iPhone Duo, la interfaz se adapta al espacio disponible. En sistemas compatibles, también puedes buscar en tu biblioteca con Siri, encontrar documentos con Spotlight y usar Atajos para controlar la reproducción.", language: "es"),
                AppPressParagraph(fragments: [
                    .text("Está disponible en el App Store y se puede descargar gratis, con opciones Premium. El 10% de los ingresos de las suscripciones se dona a "),
                    .link(title: "AMMEC", target: "https://www.ammec.org/"),
                    .text(", una asociación valenciana que apoya a personas con discapacidades físicas y a sus familias.")
                ], language: "es"),
                AppPressParagraph(fragments: [
                    .text("En 2026, Xarra fue una de las cinco ganadoras de los "),
                    .link(title: "Premios Gaady", target: "https://gaad.foundation/what-we-do/gaadys/winners/xarra"),
                    .text(" de la GAAD Foundation. En una "),
                    .link(title: "entrevista con Jávea.com", target: PressArticle.xarraGaadyInterview.url),
                    .text(", Dani cuenta cómo fue recoger el premio en San Francisco y qué ha supuesto para Xarra.")
                ], language: "es"),
                AppPressParagraph(fragments: [
                    .text("Para entrevistas o materiales de prensa: "),
                    .link(title: "hello@accessibilityUpTo11.com", target: "mailto:hello@accessibilityUpTo11.com"),
                    .text(".")
                ], language: "es")
            ],
            links: [
                AppPressAction(title: "Ver la demostración de Xarra en español", target: "https://www.youtube.com/watch?v=0BES0gr123I")
            ]
        )
    )
}
