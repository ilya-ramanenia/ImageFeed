//
//  FeedViewModelTests.swift
//  ImageFeedTests
//
//  Created by ilya Ramanenia on 27/08/2026.
//

import XCTest
@testable import ImageFeed

@MainActor
final class FeedViewModelTests: XCTestCase {
    func testLoadFeedFillsTwoPagesAndSearchLeavesFeed() async throws {
        let repository = fakeRepository(pages: 2)
        repository.onSearch = { _, page in testPage(page: page, count: 2, hasMore: false) }
        let viewModel = feedViewModel(repository)
        let feedCount = AppConfig.feedPageSize * 2

        await viewModel.loadFeedIfNeeded()
        XCTAssertEqual(viewModel.feed.items.count, feedCount)
        XCTAssertEqual(viewModel.feed.page, 2)
        XCTAssertEqual(repository.curatedPages, [1, 2])

        viewModel.query = "cats"
        await viewModel.onQueryChanged()
        XCTAssertEqual(viewModel.search.items.count, 2)
        XCTAssertEqual(viewModel.feed.items.count, feedCount)
        XCTAssertEqual(repository.searchCalls.first?.0, "cats")

        viewModel.query = ""
        await viewModel.onQueryChanged()
        XCTAssertTrue(viewModel.search.items.isEmpty)
        XCTAssertEqual(viewModel.feed.items.count, feedCount)
    }

    func testLoadMoreDropsPrefetchOlderThanLastPage() async throws {
        let prefetcher = RecordingPrefetcher()
        let viewModel = feedViewModel(fakeRepository(pages: 3), prefetcher: prefetcher)

        await viewModel.loadFeedIfNeeded()
        await viewModel.loadMore(.feed)

        XCTAssertEqual(viewModel.feed.page, 3)
        XCTAssertEqual(prefetcher.stopBatchCalls.last?.map(\.id).first, "1-0")
        XCTAssertEqual(prefetcher.stopBatchCalls.last?.count, AppConfig.feedPageSize)
        XCTAssertEqual(prefetcher.prefetchCalls.last?.map(\.id).first, "3-0")
    }

    func testReloadFailureKeepsOnScreenFeed() async {
        let repository = fakeRepository(pages: 1, count: 2)
        let viewModel = feedViewModel(repository)

        await viewModel.loadFeedIfNeeded()
        XCTAssertEqual(viewModel.feed.items.count, 2)

        repository.onCurated = { _ in throw TestError.offline }
        await viewModel.reload(.feed)
        XCTAssertEqual(viewModel.feed.items.count, 2)
        XCTAssertEqual(viewModel.feed.items.first?.id, "1-0")
        XCTAssertNotNil(viewModel.feed.error)
    }
}
