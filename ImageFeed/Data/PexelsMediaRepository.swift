//
//  PexelsMediaRepository.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

final class PexelsMediaRepository: MediaRepository {
    private let api: PexelsAPIClient
    private let pageSize: Int

    init(api: PexelsAPIClient, pageSize: Int = AppConfig.feedPageSize) {
        self.api = api
        self.pageSize = pageSize
    }

    func curated(page: Int) async throws -> MediaPage {
        makePage(from: try await api.curated(page: page, perPage: pageSize))
    }

    func search(query: String, page: Int) async throws -> MediaPage {
        makePage(from: try await api.search(query: query, page: page, perPage: pageSize))
    }

    private func makePage(from response: PexelsResponse) -> MediaPage {
        let items = response.photos.compactMap { photo -> MediaItem? in
            // `medium` is a network choice (bytes)
            // decode size is a later, separate choice
            // TODO: keep large URL for fullscreen; grid may still use medium
            guard let url = URL(string: photo.src.medium) else { return nil }
            return MediaItem(id: photo.id, imageURL: url, alt: photo.alt ?? "", width: photo.width, height: photo.height)
        }

        return MediaPage(items: items, hasMore: response.photos.count == pageSize)
    }
}
