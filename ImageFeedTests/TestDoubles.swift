//
//  TestDoubles.swift
//  ImageFeedTests
//
//  Created by ilya Ramanenia on 27/08/2026.
//

import Foundation
@testable import ImageFeed

enum TestError: Error {
    case offline
}

func testItem(page: Int, index: Int) -> MediaItem {
    MediaItem(id: "\(page)-\(index)", gridURL: URL(string: "https://example.com/\(page)-\(index).jpg")!, fullscreenURL: URL(string: "https://example.com/\(page)-\(index)-full.jpg")!, alt: "alt \(page)-\(index)", width: 200, height: 100)
}

func testPage(page: Int, count: Int = AppConfig.feedPageSize, hasMore: Bool) -> MediaPage {
    MediaPage(items: (0..<count).map { testItem(page: page, index: $0) }, hasMore: hasMore)
}

@MainActor
func feedViewModel(_ repository: MediaRepository, prefetcher: ImagePrefetching = RecordingPrefetcher()) -> FeedViewModel {
    FeedViewModel(repository: repository, imagePrefetcher: prefetcher, searchDebounceDelay: .zero)
}

func fakeRepository(pages: Int, count: Int = AppConfig.feedPageSize) -> FakeMediaRepository {
    let repository = FakeMediaRepository()
    repository.onCurated = { page in testPage(page: page, count: count, hasMore: page < pages) }
    return repository
}

func pexelsURL(_ file: String) -> String { "https://ex.com/\(file)" }

func pexelsPhotoJSON(id: Int, width: Int = 200, height: Int = 100, alt: String? = "a", medium: String? = nil, large2x: String? = nil) -> String {
    let altJSON = alt.map { "\"\($0)\"" } ?? "null"
    let grid = medium ?? pexelsURL("\(id).jpg")
    let full = large2x ?? pexelsURL("\(id)l.jpg")
    return "{\"id\":\(id),\"width\":\(width),\"height\":\(height),\"alt\":\(altJSON),\"src\":{\"medium\":\"\(grid)\",\"large2x\":\"\(full)\"}}"
}

func pexelsJSON(page: Int, perPage: Int = 30, total: Int, photos: [String]) -> String {
    "{\"page\":\(page),\"per_page\":\(perPage),\"total_results\":\(total),\"photos\":[\(photos.joined(separator: ","))]}"
}

func pexelsPage(page: Int, total: Int, photos: [String]) async throws -> MediaPage {
    try await PexelsMediaRepository(api: PexelsAPIClient(networkClient: StubNetworkClient(json: pexelsJSON(page: page, total: total, photos: photos)), apiKey: "test"), pageSize: 30).curated(page: page)
}

final class FakeMediaRepository: MediaRepository {
    var onCurated: (Int) async throws -> MediaPage = { _ in throw TestError.offline }
    var onSearch: (String, Int) async throws -> MediaPage = { _, _ in throw TestError.offline }
    var curatedPages: [Int] = []
    var searchCalls: [(String, Int)] = []

    func curated(page: Int) async throws -> MediaPage {
        curatedPages.append(page)
        return try await onCurated(page)
    }

    func search(query: String, page: Int) async throws -> MediaPage {
        searchCalls.append((query, page))
        return try await onSearch(query, page)
    }
}

final class RecordingPrefetcher: ImagePrefetching {
    var prefetchCalls: [[MediaItem]] = []
    var stopBatchCalls: [[MediaItem]] = []
    var stopAllCount = 0

    func prefetch(_ items: [MediaItem]) {
        prefetchCalls.append(items)
    }

    func stop(_ items: [MediaItem]) {
        stopBatchCalls.append(items)
    }

    func stop() {
        stopAllCount += 1
    }
}

final class StubNetworkClient: NetworkClient {
    let data: Data

    init(json: String) {
        data = Data(json.utf8)
    }

    func send<T: Decodable>(_ request: URLRequest, responseType: T.Type) async throws -> T {
        try JSONDecoder().decode(T.self, from: data)
    }
}
