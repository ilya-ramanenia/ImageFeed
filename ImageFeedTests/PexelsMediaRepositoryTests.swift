//
//  PexelsMediaRepositoryTests.swift
//  ImageFeedTests
//
//  Created by ilya Ramanenia on 27/08/2026.
//

import XCTest
@testable import ImageFeed

final class PexelsMediaRepositoryTests: XCTestCase {
    func testMapsPageIndexIdsKeepsDuplicatesAndDropsBadMedium() async throws {
        let page = try await pexelsPage(page: 3, total: 90, photos: [
            pexelsPhotoJSON(id: 10, alt: "one", medium: pexelsURL("a.jpg"), large2x: pexelsURL("a2.jpg")),
            pexelsPhotoJSON(id: 10, alt: "dup", medium: pexelsURL("b.jpg"), large2x: pexelsURL("b2.jpg")),
            pexelsPhotoJSON(id: 11, alt: nil, medium: "", large2x: pexelsURL("c2.jpg")),
            pexelsPhotoJSON(id: 12, alt: "soft", medium: pexelsURL("d.jpg"), large2x: ""),
        ])

        XCTAssertEqual(page.items.map(\.id), ["3-0", "3-1", "3-3"])
        XCTAssertEqual(page.items.map(\.alt), ["one", "dup", "soft"])
        XCTAssertEqual(page.items.map(\.gridURL.absoluteString), [pexelsURL("a.jpg"), pexelsURL("b.jpg"), pexelsURL("d.jpg")])
        XCTAssertEqual(page.items.map(\.fullscreenURL.absoluteString), [pexelsURL("a2.jpg"), pexelsURL("b2.jpg"), pexelsURL("d.jpg")])
        XCTAssertEqual(page.items[0].aspectRatio, 2, accuracy: 0.001)
        XCTAssertFalse(page.hasMore)
    }

    func testHasMoreWhenPageIsFull() async throws {
        let page = try await pexelsPage(page: 1, total: 100, photos: (0..<30).map { pexelsPhotoJSON(id: $0) })
        XCTAssertEqual(page.items.count, 30)
        XCTAssertTrue(page.hasMore)
    }
}
