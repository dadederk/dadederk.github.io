import Foundation

enum XarraPressKitPublisher {
    static var files: [String] {
        let kit = AppPressKit.xarra
        let sections = [kit.screenshots].compactMap { $0 } + kit.additionalMediaSections
        var paths = sections.flatMap { section in
            section.items.map { section.root + $0.filename }
        }
        paths += kit.icons?.downloads.map(\.path) ?? []
        paths += kit.developer?.photos.map(\.fullResolutionPath) ?? []
        // The kit also includes a close-up that isn't in the on-page gallery.
        paths.append("/Images/Site/Apps/Xarra/Press/xarra-thames-path-close-up.jpg")
        paths.append("/Downloads/XarraPressKit/README.txt")
        return paths
    }

    static func publish(in buildDirectory: URL) throws {
        guard let archive = AppPressKit.xarra.archive else { return }
        let destination = buildDirectory.appendingPathComponent(archive.path)
        let zip = Process()
        zip.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        // Keep the existing flat archive and fail if any source file is missing.
        zip.arguments = ["-q", "-j", "-X", "-MM", destination.path]
            + files.map { buildDirectory.appendingPathComponent($0).path }
        try zip.run()
        zip.waitUntilExit()
        guard zip.terminationStatus == 0 else {
            throw NSError(domain: "XarraPressKitPublisher", code: Int(zip.terminationStatus),
                          userInfo: [NSLocalizedDescriptionKey: "Could not create \(archive.filename)"])
        }
    }
}
