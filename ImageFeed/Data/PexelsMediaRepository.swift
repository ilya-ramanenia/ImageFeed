//
//  PexelsMediaRepository.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

final class PexelsMediaRepository: MediaRepository {
    private let api: PexelsAPIClient

    init(api: PexelsAPIClient) {
        self.api = api
    }

    func loadFeed() async throws -> [MediaItem] {
        let response = try await api.curated(page: 1, perPage: 20)

        return response.photos.compactMap { photo in
            guard let url = URL(string: photo.src.medium) else {
                return nil
            }

            return MediaItem(id: photo.id, imageURL: url)
        }
    }
}
