//
//  MediaRepository.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

protocol MediaRepository {
    func loadFeed() async throws -> [MediaItem]
}
