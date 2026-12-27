import Foundation
import Ignite
import SwiftSoup

struct ReadingEstimate {
    let wordCount: Int

    init?(markdown: String) {
        self.init(html: MarkdownToHTML(markdown: markdown, removeTitleFromBody: false).body)
    }

    init?(html: String) {
        // Article.text includes markup. Count the words in link labels, not their URLs.
        guard let text = try? SwiftSoup.parseBodyFragment(html).text() else { return nil }
        self.init(wordCount: text.matches(of: #/\w+(?:['’-]\w+)*/#).count)
    }

    init?(wordCount: Int) {
        guard wordCount > 0 else { return nil }
        self.wordCount = wordCount
    }

    var summary: String {
        // Match Ignite's Article.estimatedReadingMinutes for both long-form collections.
        let minutes = Int(ceil(Double(wordCount) / 250))
        let words = wordCount == 1 ? "1 word" : "\(wordCount.formatted()) words"
        let time = minutes == 1 ? "1 minute" : "\(minutes) minutes"
        return "\(words) · \(time) to read"
    }
}
