//
//  MediaRepository.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

protocol MediaRepository {
    func curated(page: Int) async throws -> MediaPage
    func search(query: String, page: Int) async throws -> MediaPage
}
