import ImageIO
import MosaicCore
import UIKit
import XCTest

@testable import Recreatium

/// Sharing (docs/ios-plan.md §9.6; parity.md row 17; QA round 2 #2): the text is
/// always a `String` item and never contains `nil`/`"null"`; the prefetched cover
/// is a second item; a missing or failing cover leaves the text share intact.
@MainActor
final class ItemShareTests: XCTestCase {
    private let trailer = """
        Shared with Recreatium
        https://ovilaro.github.io/recreatium/
        """

    // MARK: Text

    func testTextOmitsEmptyFragments() throws {
        let game = try DetailTestItems.game(name: "Celeste")

        // The short description is present; the summary is nil and must not be
        // rendered as an empty line, "nil" or "null".
        let text = ShareFiles.text(for: game)
        XCTAssertEqual(
            text,
            """
            You might be interested in this videogame:

            Celeste (2020)

            \(trailer)
            """
        )
        XCTAssertFalse(text.contains("null"))
        XCTAssertFalse(text.contains("\n\n\n"))
        XCTAssertFalse(text.hasSuffix("\n"))
    }

    func testABookTextUsesTheBookIntroAndDropsTheOpenLibraryLink() throws {
        let item = try DetailTestItems.book(name: "Dune")

        let text = ShareFiles.text(for: item)
        XCTAssertEqual(
            text,
            """
            You might be interested in this book:

            Dune (Frank Herbert, 1965)

            \(trailer)
            """
        )
        XCTAssertFalse(text.contains("openlibrary.org"))
    }

    func testAShortSummaryIsKeptInFull() throws {
        let item = try DetailTestItems.game(name: "Celeste", summary: "A climb up a mountain.")

        let text = ShareFiles.text(for: item)
        XCTAssertEqual(
            text,
            """
            You might be interested in this videogame:

            Celeste (2020)

            A climb up a mountain.

            \(trailer)
            """
        )
    }

    // MARK: Title line (QA round 5 #3)

    func testTheTitleCarriesTheAuthorAndYearInParentheses() {
        XCTAssertEqual(
            ShareFiles.titleLine(
                name: "Dune",
                shortDesc: " Frank Herbert, (1965)",
                category: .book
            ),
            "Dune (Frank Herbert, 1965)"
        )
        XCTAssertEqual(
            ShareFiles.titleLine(
                name: "Dune",
                shortDesc: " Frank Herbert, Brian Herbert, (1965)",
                category: .book
            ),
            "Dune (Frank Herbert, Brian Herbert, 1965)"
        )
        XCTAssertEqual(
            ShareFiles.titleLine(name: "Celeste", shortDesc: " (2020)", category: .game),
            "Celeste (2020)"
        )
        // A game's type is dropped: only the year goes beside the title.
        XCTAssertEqual(
            ShareFiles.titleLine(
                name: "Red Dead Redemption",
                shortDesc: " Main Game (2010)",
                category: .game
            ),
            "Red Dead Redemption (2010)"
        )
        XCTAssertEqual(
            ShareFiles.titleLine(
                name: "Celeste",
                shortDesc: "No release date",
                category: .game
            ),
            "Celeste (No release date)"
        )
        XCTAssertEqual(
            ShareFiles.titleLine(
                name: "Dune",
                shortDesc: " (No publication date)",
                category: .book
            ),
            "Dune (No publication date)"
        )
        XCTAssertEqual(
            ShareFiles.titleLine(name: "Dune", shortDesc: "  ", category: .book),
            "Dune"
        )
    }

    func testATypedGameSharesOnlyTheYear() throws {
        let item = try DetailTestItems.game(name: "Red Dead Redemption", gameType: "Main Game")

        XCTAssertEqual(
            ShareFiles.text(for: item),
            """
            You might be interested in this videogame:

            Red Dead Redemption (2020)

            \(trailer)
            """
        )
    }

    func testALongSummaryIsTruncatedWithAnEllipsis() throws {
        let summary = String(repeating: "a", count: ShareFiles.summaryMaxLength) + "TAIL"
        let item = try DetailTestItems.game(name: "Celeste", summary: summary)

        let text = ShareFiles.text(for: item)

        XCTAssertTrue(text.contains(String(repeating: "a", count: ShareFiles.summaryMaxLength) + "…"))
        XCTAssertFalse(text.contains("TAIL"))
        XCTAssertFalse(text.contains(String(repeating: "a", count: ShareFiles.summaryMaxLength + 1)))
    }

    func testASummaryAtExactlyTheLimitHasNoEllipsis() throws {
        let summary = String(repeating: "b", count: ShareFiles.summaryMaxLength)
        let item = try DetailTestItems.game(name: "Celeste", summary: summary)

        let text = ShareFiles.text(for: item)

        XCTAssertFalse(text.contains("…"))
        XCTAssertTrue(text.contains(summary))
    }

    // MARK: Items

    func testAShareWithoutACoverIsTheTextItemOnly() throws {
        let item = try DetailTestItems.game(name: "Celeste")

        let items = ShareFiles.items(for: item, cover: nil)

        XCTAssertEqual(items.count, 1)
        guard case let .text(text) = try XCTUnwrap(items.first) else {
            return XCTFail("The first share item must be the text")
        }
        XCTAssertEqual(text, ShareFiles.text(for: item))
    }

    func testAShareWithACoverIsTextThenTheCover() throws {
        let item = try DetailTestItems.game(name: "Celeste")
        let cover = Data([0xFF, 0xD8, 0xFF, 0xD9])

        let items = ShareFiles.items(for: item, cover: cover)

        XCTAssertEqual(items.count, 2)
        guard case .text = items[0] else {
            return XCTFail("The text must come first so a single-item receiver takes it")
        }
        guard case let .cover(data) = items[1] else {
            return XCTFail("The second share item must be the cover")
        }
        XCTAssertEqual(data, cover)
    }

    // MARK: Image prefetch

    func testThePrefetchWritesADownsampledJPEG() async throws {
        let source = try makeJPEG(size: 1600)
        let item = try DetailTestItems.game(
            name: "Celeste",
            coverURL: "//images.example.com/t_thumb/cover.jpg"
        )
        let coverURL = try XCTUnwrap(item.display.coverURL)

        let fetched = await ShareFiles.fetchImageData(
            from: coverURL,
            images: StubImageLoader(outcome: .data(source))
        )
        let jpeg = try XCTUnwrap(fetched)
        XCTAssertEqual(jpeg.prefix(2), Data([0xFF, 0xD8]))

        let imageSource = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
        let properties = try XCTUnwrap(
            CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any]
        )
        let width = try XCTUnwrap(properties[kCGImagePropertyPixelWidth] as? Int)
        let height = try XCTUnwrap(properties[kCGImagePropertyPixelHeight] as? Int)
        XCTAssertLessThanOrEqual(max(width, height), ShareFiles.imageMaxPixelSize)
    }

    func testAFailedCoverDownloadBecomesTextOnly() async throws {
        let item = try DetailTestItems.game(
            name: "Celeste",
            coverURL: "//images.example.com/t_thumb/cover.jpg"
        )
        let coverURL = try XCTUnwrap(item.display.coverURL)

        let jpeg = await ShareFiles.fetchImageData(
            from: coverURL,
            images: StubImageLoader(outcome: .failure)
        )

        XCTAssertNil(jpeg, "A failed download must not produce a cover item")
        XCTAssertEqual(ShareFiles.items(for: item, cover: jpeg).count, 1)
        XCTAssertEqual(
            ShareFiles.text(for: item),
            """
            You might be interested in this videogame:

            Celeste (2020)

            \(trailer)
            """
        )
    }

    // MARK: Helpers

    private func makeJPEG(size: CGFloat) throws -> Data {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: size, height: size),
            format: format
        )
        let image = renderer.image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size, height: size))
        }
        return try XCTUnwrap(image.jpegData(compressionQuality: 0.8))
    }
}

private struct StubImageLoader: ImageLoading {
    enum Outcome: Sendable {
        case data(Data)
        case failure
    }

    let outcome: Outcome

    func data(for url: URL) async throws -> Data {
        switch outcome {
        case .data(let data):
            return data
        case .failure:
            throw DetailTestError.unimplemented
        }
    }
}
