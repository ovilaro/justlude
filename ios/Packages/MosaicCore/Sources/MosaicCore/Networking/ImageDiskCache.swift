import CryptoKit
import Foundation

/// Raw cover bytes kept on disk, one file per URL (QA round 5 #2). The HTTP
/// `URLCache` does not retain Open Library covers across app launches because
/// they arrive through a chain of redirects, so each cover is kept here once
/// downloaded; the system clears it with the app's caches directory.
public actor ImageDiskCache {
    private let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    /// The cache under the app's `Library/Caches` directory.
    public static func standard() -> ImageDiskCache {
        let fileManager = FileManager.default
        let base = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return ImageDiskCache(
            directory: base.appending(path: "CoverCache", directoryHint: .isDirectory)
        )
    }

    public func data(for url: URL) -> Data? {
        try? Data(contentsOf: fileURL(for: url))
    }

    public func store(_ data: Data, for url: URL) {
        let target = fileURL(for: url)
        do {
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
            try data.write(to: target, options: .atomic)
        } catch {
            // A failed cache write never fails the image load.
        }
    }

    public func removeAll() {
        try? FileManager.default.removeItem(at: directory)
    }

    private nonisolated func fileURL(for url: URL) -> URL {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        let name = digest.map { String(format: "%02x", $0) }.joined()
        return directory.appending(path: name, directoryHint: .notDirectory)
    }
}
