import Foundation

/// Ignite looks up variants on disk using the percent-encoded URL. Source paths
/// now omit spaces. Preserve the previous public URLs for shared and cached pages.
enum LegacyArtworkPublisher {
    static func publish(in buildDirectory: URL) throws {
        for parent in ["Images/Site", "Images/Optimized/Site"] {
            let directory = buildDirectory.appendingPathComponent(parent)
            let current = directory.appendingPathComponent("MoreContent")
            guard FileManager.default.fileExists(atPath: current.path) else { continue }
            try FileManager.default.copyItem(at: current, to: directory.appendingPathComponent("More Content"))
        }
    }
}
