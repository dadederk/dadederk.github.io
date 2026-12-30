import Foundation

enum AppPressKitPublisher {
    static func files(for kit: AppPressKit) -> [String] {
        let sections = [kit.screenshots].compactMap { $0 } + kit.additionalMediaSections
        var paths = sections.flatMap { section in
            section.items.map { section.root + $0.filename }
        }
        paths += kit.icons?.downloads.map(\.path) ?? []
        paths += kit.developer?.photos.map(\.fullResolutionPath) ?? []
        return paths + kit.archiveExtras
    }

    static func publish(in buildDirectory: URL) throws {
        for kit in AppPressKits.all {
            guard let archive = kit.archive else { continue }
            try publish(archive, paths: files(for: kit), in: buildDirectory)
        }
    }

    private static func publish(_ archive: AppPressDownload, paths: [String], in buildDirectory: URL) throws {
        let destination = buildDirectory.appendingPathComponent(archive.path)
        let zip = Process()
        zip.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        // Keep the existing flat archive and fail if any source file is missing.
        zip.arguments = ["-q", "-j", "-X", "-MM", destination.path]
            + paths.map { buildDirectory.appendingPathComponent($0).path }
        try zip.run()
        zip.waitUntilExit()
        guard zip.terminationStatus == 0 else {
            throw NSError(domain: "AppPressKitPublisher", code: Int(zip.terminationStatus),
                          userInfo: [NSLocalizedDescriptionKey: "Could not create \(archive.filename)"])
        }
    }
}
