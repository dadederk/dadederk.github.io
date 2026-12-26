import Ignite

/// The profile follows the mobile reading order, with the photo beside the text on desktop.
struct AuthorInfoPanel: HTML {
    @MainActor var body: some HTML {
        Section {
            Section {
                Text("Dani Devesa Derksen-Staats")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("iOS Developer & Accessibility Advocate")
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .margin(.bottom, .none)
            }
            .class("card-header")

            Section {
                Image("/Images/Site/Global/dani.jpg", description: "Dani in a flat cap and navy sweater in the hills of Tuscany.")
                    .resizable()
            }
            .class("author-portrait")

            Section {
                Text("Dani is an iOS engineer and accessibility specialist from Xàbia, Spain, and is based in London. He's having a blast working at Yoto!")

                Text("He's loved working at Apple (Contractor), Spotify, Skyscanner, and the BBC, where he gained valuable experience making iOS apps more inclusive and fostering organisational cultures that prioritise accessibility.")

                Text("Sometimes, he lets Xcode take a break and shares his passion for accessibility at conferences.")

                Text("He is the author of the book \"Developing Accessible iOS Apps\", and likes to keep himself busy by writing iOS and accessibility tips on social media with the hashtag #365DaysIOSAccessibility.")
                    .margin(.bottom, .none)
            }
            .class("card-body")

            Section {
                SocialLinksPanel()
            }
            .class("card-footer", "text-body-secondary")
        }
        .class("card", "author-profile", "overflow-hidden", "text-break")
    }
}
