//
//  AppContainer.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

struct AppContainer {
    let mediaRepository: MediaRepository

    init() {
        let networkClient = URLSessionNetworkClient()
        let apiClient = PexelsAPIClient(networkClient: networkClient, apiKey: AppConfig.apiKey)
        mediaRepository = PexelsMediaRepository(api: apiClient)
    }
}
