import Foundation

/// Ignite page bodies cannot throw. Resolve each input once and propagate any
/// failure before rendering, so validation and rendering see identical data.
struct RequiredContent<Value> {
    private let result: Result<Value, Error>

    init(_ load: () throws -> Value) {
        result = Result(catching: load)
    }

    func validate() throws {
        _ = try result.get()
    }

    var value: Value {
        switch result {
        case .success(let value): return value
        case .failure(let error):
            preconditionFailure("Render requested before validating content: \(error.localizedDescription)")
        }
    }
}

struct ContentError: LocalizedError {
    let path: String
    let reason: String

    init(_ file: URL, _ reason: String) {
        path = file.path
        self.reason = reason
    }

    var errorDescription: String? { "\(path): \(reason)" }
}

enum ContentFiles {
    static func validate() throws {
        try Days365Loader.posts.validate()
        try OffTopicLoader.posts.validate()
        try BlogSitemapEntry.posts.validate()
        try ResourcesMarkdownLoader.resources.validate()
        try MarkdownContentLoader.items.validate()
        try AppsJSONLoader.apps.validate()
        try AppsJSONLoader.legalDocuments.validate()
        try BlogFeaturedContentLoader.validate()
    }

    static func load<T>(_ path: String, extension suffix: String = "md",
                        parse: (URL) throws -> T?) throws -> [T] {
        let directory = URL(fileURLWithPath: path, isDirectory: true)
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == suffix }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        guard !files.isEmpty else { throw ContentError(directory, "No .\(suffix) files found") }
        return try files.map { file in
            guard let item = try parse(file) else {
                throw ContentError(file, "Invalid or incomplete content")
            }
            return item
        }
    }

    static func decode<T: Decodable>(_ type: T.Type, at file: URL) throws -> T {
        let data = try Data(contentsOf: file)
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw ContentError(file, "Invalid JSON: \(error)")
        }
    }

    static func parseDate(_ value: String) -> Date? {
        let iso8601 = ISO8601DateFormatter()
        iso8601.formatOptions = [.withInternetDateTime]
        if let parsed = iso8601.date(from: value) {
            return parsed
        }

        let withTime = DateFormatter()
        withTime.locale = Locale(identifier: "en_US_POSIX")
        withTime.dateFormat = "yyyy-MM-dd HH:mm"
        withTime.timeZone = TimeZone(identifier: "UTC")
        if let parsed = withTime.date(from: value) {
            return parsed
        }

        let dateOnly = DateFormatter()
        dateOnly.locale = Locale(identifier: "en_US_POSIX")
        dateOnly.dateFormat = "yyyy-MM-dd"
        dateOnly.timeZone = TimeZone(identifier: "UTC")
        return dateOnly.date(from: value)
    }
}
