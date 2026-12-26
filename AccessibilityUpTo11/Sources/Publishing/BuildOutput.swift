import CBuildOutput
import Foundation

enum BuildOutput {
    /// Keep the previous site available until generation and validation both succeed.
    @MainActor static func publish(
        in project: URL,
        generate: (URL) async throws -> Void
    ) async throws {
        let files = FileManager.default
        let destination = project.appendingPathComponent("Build", isDirectory: true)
        let staging = project.appendingPathComponent(".build/site-\(UUID().uuidString)", isDirectory: true)
        try files.createDirectory(at: staging, withIntermediateDirectories: true)
        defer {
            // Either an unfinished build or the previous site after a successful swap.
            if files.fileExists(atPath: staging.path) {
                do {
                    try files.removeItem(at: staging)
                } catch {
                    BuildLogger.warning(.build, "Could not remove \(staging.path): \(error.localizedDescription)")
                }
            }
        }

        try await generate(staging)
        let home = staging.appendingPathComponent("index.html")
        let attributes = try home.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard attributes.isRegularFile == true, (attributes.fileSize ?? 0) > 0 else {
            throw CocoaError(.fileReadCorruptFile, userInfo: [NSFilePathErrorKey: home.path])
        }

        let status = install_site_directory(staging.path, destination.path)
        guard status == 0 else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(status), userInfo: [NSFilePathErrorKey: destination.path])
        }
    }
}
