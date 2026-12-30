extension AppPressKit {
    private static let retroRapidPage = "/apps/retrorapid/"
    private static let retroRapidStoreURL = "https://apps.apple.com/app/id6758641625"
    private static let accessibleGamesPost = "/post/2026-02-22-01/"

    static let retroRapid = AppPressKit(
        appSlug: "retrorapid",
        tagline: "Dodge traffic and chase high scores in a retro arcade racer. Turn on audio cues in Settings to hear which lanes are safe.",
        productURL: retroRapidPage,
        storeURL: retroRapidStoreURL,
        headerIconPath: "/Images/Site/Apps/RetroRapid/Press/retrorapid-icon-1024.png",
        archive: AppPressDownload(
            title: "Download press kit (ZIP)",
            path: "/Downloads/retrorapid-press-kit.zip",
            filename: "retrorapid-press-kit.zip"
        ),
        archiveExtras: ["/Downloads/RetroRapidPressKit/README.txt"],
        facts: [
            AppPressFact("Price", "Free to download. Unlimited Plays (and some extra perks like icons and game skins) is a one-time purchase of US $2.99. Regional pricing applies."),
            AppPressFact("Platforms", "iPhone (including iPhone Duo), iPad, Mac and Apple Watch. OS 26.0 or later."),
            AppPressFact(
                "Availability",
                value: AppPressParagraph(fragments: [
                    .text("Available on the "),
                    .link(title: "App Store", target: retroRapidStoreURL),
                    .text(" since February 2026.")
                ])
            ),
            AppPressFact(
                "Developer",
                value: AppPressParagraph(fragments: [
                    .link(title: "Dani Devesa Derksen-Staats", target: "/about/"),
                    .text(", independent developer and accessibility specialist.")
                ])
            ),
            AppPressFact("Privacy", "No data collection, ads, analytics or tracking. Solo racing works offline."),
            AppPressFact(
                "Giving back",
                value: AppPressParagraph(fragments: [
                    .text("10% of proceeds go to "),
                    .link(title: "AMMEC", target: "https://www.ammec.org/"),
                    .text(", a Valencian nonprofit supporting people with physical disabilities and their families.")
                ])
            )
        ],
        recognitionTitle: "Coverage",
        recognitionBanner: nil,
        about: AppPressAbout(
            showNameOrigin: false,
            inBrief: [
                AppPressParagraph(fragments: [
                    .link(title: "RetroRapid!", target: retroRapidPage),
                    .text(" gives you three lanes and three lives. Steer left or right to overtake as many cars as you can before the traffic gets too fast. Race a friend over SharePlay and you’ll both face exactly the same traffic.")
                ]),
                AppPressParagraph(fragments: [
                    .text("With audio cues switched on, each lane has its own musical note. You can listen to the notes for the clear lanes one at a time or together as a chord. Dani explains how feedback from the AppleVis community shaped the tutorial in "),
                    .link(title: "Learning to develop more accessible iOS games", target: accessibleGamesPost),
                    .text(".")
                ])
            ],
            storyTitle: "Why I built RetroRapid!",
            storyAttribution: "Dani Devesa Derksen-Staats, creator of RetroRapid!",
            story: [
                AppPressParagraph("I had a little LCD racing game when I was a kid. You could only move left or right. Years later, when I wanted to make a game for Apple Watch, I thought of that little handheld. Could I make a racing game you could play by ear?"),
                AppPressParagraph("The prototype spent more than seven years in a drawer. Then I showed it to someone at the ARCtic conference in Oulu, Finland. A few minutes later, people were playing it, comparing scores and teasing me about releasing it."),
                AppPressParagraph("I thought it would be fun to release it before the end of the conference. So I did!")
            ]
        ),
        demoVideo: nil,
        features: [
            AppPressFeature(title: "Audio cues and accessibility", description: "Optional audio cues use C for the left lane, E for the middle and G for the right. Players can also use VoiceOver with Direct Touch, haptics, Larger Text, high contrast, Reduce Motion and Big Cars."),
            AppPressFeature(title: "SharePlay races", description: "Race a friend live on iPhone, iPad or Mac. Follow each other’s score and remaining lives, then jump straight into a rematch."),
            AppPressFeature(title: "Controls", description: "Tap or swipe on iPhone and iPad, use the keyboard on Mac or turn the Digital Crown on Apple Watch. The game also supports game controllers and a tabletop layout on iPhone Duo."),
            AppPressFeature(title: "Game Center", description: "Chase friends’ best scores marked on the road, climb the leaderboards and unlock 22 achievements."),
            AppPressFeature(title: "Free play", description: "On iPhone, iPad and Mac, play nine solo runs on the first day and three each day after that. SharePlay races never count towards the daily limit. Apple Watch has no limit."),
            AppPressFeature(title: "Visual styles", description: "Each platform comes with its own look. Unlimited Plays unlocks all four styles (Pocket, LCD, Cartridge and CRT) on iPhone, iPad and Mac, plus alternate icons on iPhone and iPad. All four styles are free on Apple Watch.")
        ],
        screenshots: AppPressMediaSection(
            title: "Screenshots",
            intro: [
                AppPressParagraph(fragments: [
                    .text("Screenshots, app icons, and artwork may be used for editorial coverage of RetroRapid. Please credit RetroRapid / Dani Devesa Derksen-Staats. Full-resolution files are in the "),
                    .link(title: "downloadable press kit", target: "/Downloads/retrorapid-press-kit.zip"),
                    .text(".")
                ])
            ],
            root: "/Images/Site/Apps/RetroRapid/Press/",
            kind: "screenshot",
            items: [
                AppPressMedia(filename: "iphone-gameplay-classic.jpeg", title: "LCD racing", details: "iPhone · 1320 × 2868 px", alt: "RetroRapid gameplay on iPhone in the LCD Style, with a player car approaching traffic on a cream three-lane road and red controls below."),
                AppPressMedia(filename: "iphone-accessibility-settings.jpeg", title: "Accessibility settings", details: "iPhone · 1320 × 2868 px", alt: "RetroRapid settings on iPhone showing audio feedback, speed warning feedback, Detailed Road, Big Cars, and Direct Touch options."),
                AppPressMedia(filename: "iphone-shareplay.jpeg", title: "Live friend race", details: "iPhone · 1320 × 2868 px", alt: "RetroRapid gameplay on iPhone during a SharePlay friend race, with the friend's avatar pinned over their car."),
                AppPressMedia(filename: "iphone-pocket-style.jpeg", title: "Pocket style", details: "iPhone · 1320 × 2868 px", alt: "RetroRapid gameplay on iPhone in the green monochrome Pocket style."),
                AppPressMedia(filename: "iphone-voiceover-achievement.jpeg", title: "VoiceOver achievement", details: "iPhone · 1320 × 2868 px", alt: "RetroRapid on iPhone showing the VoiceOver Controls Game Center achievement after a completed run."),
                AppPressMedia(filename: "ipad-friend-score-marker.jpeg", title: "Friend score marker", details: "iPad · 5504 × 4128 px", alt: "RetroRapid gameplay on iPad with a Game Center friend marker floating beside traffic on the road."),
                AppPressMedia(filename: "mac-best-score.png", title: "Best-score chase", details: "Mac · 2024 × 1672 px", alt: "RetroRapid on Mac showing a completed run, new record, and the next friend's score over the racing screen."),
                AppPressMedia(filename: "mac-crt-style.png", title: "CRT style on Mac", details: "Mac · 2024 × 1672 px", alt: "RetroRapid gameplay on Mac using the platform-default CRT style, with a crashed car beside the road and a Speed increasing banner."),
                AppPressMedia(filename: "apple-watch-gameplay.jpeg", title: "Race on Apple Watch", details: "Apple Watch · 422 × 514 px", alt: "RetroRapid gameplay on Apple Watch in the green Pocket style, with score, lives, pause, and close controls around the road.")
            ],
            columnWidth: 4
        ),
        icons: AppPressIconSection(
            intro: [
                AppPressParagraph("The Classic app icon pairs a monochrome pixel racer with RetroRapid’s signature pink.")
            ],
            downloads: [
                AppPressDownload(title: "Download 1024 × 1024 PNG", path: "/Images/Site/Apps/RetroRapid/Press/retrorapid-icon-1024.png", filename: "retrorapid-icon-1024.png"),
                AppPressDownload(title: "Download 512 × 512 PNG", path: "/Images/Site/Apps/RetroRapid/Press/retrorapid-icon-512.png", filename: "retrorapid-icon-512.png"),
                AppPressDownload(title: "Download 256 × 256 PNG", path: "/Images/Site/Apps/RetroRapid/Press/retrorapid-icon-256.png", filename: "retrorapid-icon-256.png")
            ]
        ),
        developer: AppPressDeveloper(photos: []),
        additionalMediaSections: [
            AppPressMediaSection(
                title: "RetroRapid! artwork",
                intro: [
                    AppPressParagraph("Pixel-art illustrations created for RetroRapid!'s SharePlay App Store event. These are promotional artworks, not gameplay screenshots.")
                ],
                root: "/Images/Site/Apps/RetroRapid/Press/",
                kind: "artwork",
                items: [
                    AppPressMedia(filename: "shareplay-event-card.png", title: "SharePlay event card", details: "App Store in-app event · 1920 × 1080 px", alt: "Pixel artwork of two retro racing cars side by side on a road at sunset."),
                    AppPressMedia(filename: "shareplay-event-details.png", title: "SharePlay event details", details: "App Store in-app event · 1080 × 1920 px", alt: "Portrait pixel artwork of two retro racing cars side by side beneath a glowing sunset.")
                ],
                columnWidth: 6
            )
        ],
        localizedSummary: AppPressLocalizedSummary(
            id: "resumen-es",
            actionTitle: "Resumen en español",
            title: "Resumen para medios en español",
            language: "es",
            contactLabel: "Para entrevistas o materiales de prensa",
            paragraphs: [
                AppPressParagraph(fragments: [
                    .link(title: "RetroRapid!", target: retroRapidPage),
                    .text(" es un juego de carreras inspirado en las maquinitas de los años 90. Tienes tres carriles y tres vidas para adelantar a tantos coches como puedas. Si activas las señales sonoras en los ajustes del juego, puedes oír qué carriles están libres. A cada carril le corresponde una nota musical.")
                ]),
                AppPressParagraph(fragments: [
                    .link(title: "Dani Devesa Derksen-Staats", target: "/about/"),
                    .text(", desarrollador de Xàbia afincado en Londres, creó el primer prototipo para el Apple Watch. Tras más de siete años en un cajón, el juego vio la luz en la conferencia ARCtic de Oulu (Finlandia), donde los asistentes le animaron a publicarlo.")
                ]),
                AppPressParagraph(fragments: [
                    .text("El juego se puede descargar gratis en el "),
                    .link(title: "App Store", target: retroRapidStoreURL),
                    .text(". En iPhone, iPad y Mac incluye nueve partidas en solitario el primer día y tres al día a partir de entonces. Un pago único permite jugar sin límite. Las carreras con amigos por SharePlay y las partidas en el Apple Watch son siempre gratuitas. El 10 % de los ingresos se destina a "),
                    .link(title: "AMMEC", target: "https://www.ammec.org/"),
                    .text(".")
                ])
            ],
            links: []
        )
    )
}
