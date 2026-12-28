import Foundation

/// Keep bookmarks to retired tag archives working on GitHub Pages, including
/// the numbered pages that were live when the series was retagged.
enum Days365TagRedirects {
    static func publish(in buildDirectory: URL) throws {
        let series = "/365-days-ios-accessibility"
        let tags = "\(series)/tag"
        let archives = ["ios": 15, "accessibility": 4, "a11y": 4, "apple": 1]
        for (slug, pages) in archives {
            for number in 1...pages {
                let suffix = number == 1 ? "" : "/page-\(number)"
                try redirect("\(tags)/\(slug)\(suffix)", to: series, in: buildDirectory)
            }
        }

        for (old, name) in Days365Loader.legacyTagNames {
            try redirect("\(tags)/\(old)", to: "\(tags)/\(Days365Loader.tagSlug(for: name))", in: buildDirectory)
        }

        let replacements = [
            "accessibility-modifiers": "swiftui",
            "accessibilitychildren": "grouping",
            "accessibilityelement/page-2": "accessibilityelement",
            "magnifier": "control-centre"
        ]
        for (old, new) in replacements {
            try redirect("\(tags)/\(old)", to: "\(tags)/\(new)", in: buildDirectory)
        }
    }

    private static func redirect(_ path: String, to target: String, in directory: URL) throws {
        let fileManager = FileManager.default
        let folder = directory.appendingPathComponent(path)
        let file = folder.appendingPathComponent("index.html")
        guard !fileManager.fileExists(atPath: file.path) else { return }
        let destination = directory.appendingPathComponent(target).appendingPathComponent("index.html")
        guard fileManager.fileExists(atPath: destination.path) else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: destination.path])
        }

        let html = """
        <!doctype html>
        <html lang="en"><head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta http-equiv="refresh" content="0;url=\(target)/" />
        <link rel="canonical" href="\(SiteMeta.absolutePageURL(for: target))" />
        <title>365 Days of iOS Accessibility</title>
        </head><body>
        <h1>365 Days of iOS Accessibility</h1>
        <p>This collection has moved. <a href="\(target)/">Browse the tips</a></p>
        </body></html>
        """
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        try html.write(to: file, atomically: true, encoding: .utf8)
    }
}
