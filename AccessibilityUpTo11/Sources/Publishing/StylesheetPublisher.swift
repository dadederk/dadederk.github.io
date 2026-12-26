import Foundation

enum StylesheetPublisher {
    /// Fingerprint the actual output, including Ignite's generated theme rules.
    static func publish(in buildDirectory: URL) throws -> [String: String] {
        let custom = buildDirectory.appendingPathComponent("custom-navigation.css")
        let css = try String(contentsOf: custom, encoding: .utf8)
        let prefix = DesignTokens.stylesheet + "\n"
        if !css.hasPrefix(prefix) {
            try (prefix + css).write(to: custom, atomically: true, encoding: .utf8)
        }

        var links = [String: String]()
        for path in ["/custom-navigation.css", "/css/ignite-core.min.css"] {
            let bytes = try Data(contentsOf: buildDirectory.appendingPathComponent(path))
            // FNV-1a gives stable cache keys across processes and platforms.
            let version = bytes.reduce(UInt64(14695981039346656037)) { ($0 ^ UInt64($1)) &* 1099511628211 }
            links[path] = path + "?v=" + String(version, radix: 16)
        }
        return links
    }
}
