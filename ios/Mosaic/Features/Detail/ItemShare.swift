import CoreTransferable
import Foundation
import ImageIO
import MosaicCore
import UniformTypeIdentifiers

/// Why a share item cannot answer a representation it does not carry.
private enum ShareItemError: Error {
    case notText
    case notCover
}

/// The two things a detail shares (docs/ios-plan.md §9.6, QA round 2 #2): the
/// text as a real `String` item, and the cover as a second item. A receiver
/// picks one representation per item, so one item carrying both arrived as a
/// `.txt` on iMessage and as nothing on WhatsApp.
enum ShareItem: Transferable, Sendable {
    case text(String)
    case cover(Data)

    static var transferRepresentation: some TransferRepresentation {
        // `String` registers `public.utf8-plain-text`, the value type receivers
        // put in a message body — not a plain-text data item they turn into a
        // file.
        ProxyRepresentation { (item: ShareItem) throws -> String in
            guard case let .text(text) = item else { throw ShareItemError.notText }
            return text
        }
        .exportingCondition { if case .text = $0 { true } else { false } }

        DataRepresentation(exportedContentType: .jpeg) { item in
            guard case let .cover(data) = item else { throw ShareItemError.notCover }
            return data
        }
        .exportingCondition { if case .cover = $0 { true } else { false } }
    }
}

/// Text composition and the cover prefetch.
enum ShareFiles {
    /// Longest summary kept in the shared text; the detail screen still shows it
    /// in full.
    static let summaryMaxLength = 300

    /// An intro line for the category, then `shortDesc` and a truncated summary
    /// when present, then the app signature and landing link. Empty fragments are
    /// omitted, never interpolated as `nil` or `"null"`.
    static func text(for item: Item) -> String {
        let display = item.display
        let intro = switch item.category {
        case .book: Strings.shareBookIntro
        case .game: Strings.shareGameIntro
        }
        var lines: [String] = ["\(intro) \(display.name)"]
        if let shortDesc = nonEmpty(display.shortDesc) {
            lines.append(shortDesc)
        }
        if let summary = nonEmpty(display.summary) {
            lines.append(truncated(summary, maxLength: summaryMaxLength))
        }
        var text = lines.joined(separator: "\n")
        if let landing = Strings.landingURL {
            text += "\n\n\(Strings.shareSignature)\n\(landing.absoluteString)"
        }
        return text
    }

    /// Cuts a summary to `maxLength` characters (trimming trailing whitespace)
    /// and marks it with an ellipsis so a receiver knows the text continues.
    static func truncated(_ value: String, maxLength: Int) -> String {
        guard value.count > maxLength else { return value }
        let prefix = value.prefix(maxLength)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return prefix + "…"
    }

    /// Text first, so an app that takes a single item takes the message; the
    /// cover follows only when the prefetch succeeded.
    static func items(for item: Item, cover: Data?) -> [ShareItem] {
        var items: [ShareItem] = [.text(text(for: item))]
        if let cover {
            items.append(.cover(cover))
        }
        return items
    }

    static func jpegData(_ image: CGImage, quality: CGFloat) -> Data? {
        let data = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(
                data as CFMutableData,
                UTType.jpeg.identifier as CFString,
                1,
                nil
            )
        else { return nil }
        CGImageDestinationAddImage(
            destination,
            image,
            [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary
        )
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }

    // MARK: Prefetch

    static let imageTimeout: Duration = .seconds(10)
    static let imageMaxPixelSize = 1200
    static let jpegQuality = 0.9

    /// The prefetch: cover bytes raced against a 10 s timeout, downsampled and
    /// JPEG-encoded once. Any failure — 404, timeout, undecodable bytes — is
    /// `nil`, which turns the share into text-only.
    static func fetchImageData(
        from url: URL,
        images: any ImageLoading,
        timeout: Duration = ShareFiles.imageTimeout
    ) async -> Data? {
        do {
            let data = try await race(
                { try await images.data(for: url) },
                timeout: timeout
            )
            guard
                let image = ImageLoader.downsample(
                    data,
                    maxPixelSize: imageMaxPixelSize
                ),
                let jpeg = jpegData(image, quality: jpegQuality)
            else { return nil }
            return jpeg
        } catch {
            return nil
        }
    }

    /// Whichever finishes first wins; the loser is cancelled.
    private static func race(
        _ work: @escaping @Sendable () async throws -> Data,
        timeout: Duration
    ) async throws -> Data {
        try await withThrowingTaskGroup(of: Data.self) { group in
            group.addTask { try await work() }
            group.addTask {
                try await Task.sleep(for: timeout)
                throw CancellationError()
            }
            guard let data = try await group.next() else {
                throw CancellationError()
            }
            group.cancelAll()
            return data
        }
    }

    // MARK: Helpers

    private static func nonEmpty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty
        else { return nil }
        return trimmed
    }
}
