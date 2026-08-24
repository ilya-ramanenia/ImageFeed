//
//  PexelsAPIClient.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

final class PexelsAPIClient {
    private let networkClient: NetworkClient
    private let apiKey: String

    init(networkClient: NetworkClient, apiKey: String) {
        self.networkClient = networkClient
        self.apiKey = apiKey
    }

    func curated(page: Int, perPage: Int) async throws -> PexelsResponse {
        var components = URLComponents(string: "https://api.pexels.com/v1/curated")!
        components.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "per_page", value: "\(perPage)")
        ]

        return try await send(components.url!)
    }

    func search(query: String, page: Int, perPage: Int) async throws -> PexelsResponse {
        var components = URLComponents(string: "https://api.pexels.com/v1/search")!
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "per_page", value: "\(perPage)")
        ]

        return try await send(components.url!)
    }

    private func send(_ url: URL) async throws -> PexelsResponse {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        return try await networkClient.send(request, responseType: PexelsResponse.self)
    }
}
