import Foundation
#if canImport(FoundationXML)
import FoundationXML
#endif

/// Read the published original. Some migrated screenshots have a JPEG filename
/// but PNG bytes, and the responsive WebP files are only used by HTML.
struct FeedEnclosure {
    let url: String
    let mimeType: String
    let length: Int

    init(path: String, in directory: URL) throws {
        guard path.hasPrefix("/Images/"), !path.split(separator: "/").contains("..") else {
            throw FeedError("Expected a local feed image at \(path)")
        }
        let file = directory.appendingPathComponent(path)
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        let header = try handle.read(upToCount: 12) ?? Data()
        if header.starts(with: [0xff, 0xd8, 0xff]) {
            mimeType = "image/jpeg"
        } else if header.starts(with: [137, 80, 78, 71, 13, 10, 26, 10]) {
            mimeType = "image/png"
        } else if header.starts(with: "RIFF".utf8), header.dropFirst(8).starts(with: "WEBP".utf8) {
            mimeType = "image/webp"
        } else {
            throw FeedError("Unsupported feed image at \(path)")
        }
        length = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard length > 0 else { throw FeedError("Missing image size for \(path)") }
        var components = URLComponents()
        components.path = path
        url = SiteMeta.absoluteAssetURL(for: components.percentEncodedPath)
    }

    var xml: String {
        #"<enclosure url="\#(XMLText.escape(url))" length="\#(length)" type="\#(mimeType)" />"#
    }
}

struct FeedError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

final class FeedValidator: NSObject, XMLParserDelegate {
    private let directory: URL
    private var failure: Error?

    init(directory: URL) {
        self.directory = directory
    }

    func validate(_ name: String) throws {
        let data = try Data(contentsOf: directory.appendingPathComponent(name))
        let parser = XMLParser(data: data)
        parser.delegate = self
        let parsed = parser.parse()
        if let failure { throw FeedError("\(name): \(failure.localizedDescription)") }
        guard parsed, parser.parserError == nil else {
            throw FeedError("Invalid XML in \(name) at line \(parser.lineNumber)")
        }
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
                qualifiedName qName: String?, attributes: [String: String]) {
        guard elementName == "enclosure" else { return }
        do {
            guard let raw = attributes["url"], let url = URLComponents(string: raw) else {
                throw FeedError("Missing enclosure URL")
            }
            let image = try FeedEnclosure(path: url.path, in: directory)
            guard raw == image.url, attributes["type"] == image.mimeType,
                  attributes["length"] == String(image.length) else {
                throw FeedError("Incorrect enclosure metadata for \(raw)")
            }
        } catch {
            failure = error
            parser.abortParsing()
        }
    }
}
