//
//  AppContainer.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Nuke

struct AppContainer {
    let mediaRepository: MediaRepository

    init() {
        // default pipeline: HTTP URLCache on Nuke's session, not URLSession.shared
#if DEBUG
        ImagePipeline.Configuration.isSignpostLoggingEnabled = true
#endif

        let networkClient = URLSessionNetworkClient()
        let apiClient = PexelsAPIClient(networkClient: networkClient, apiKey: AppConfig.apiKey)
        mediaRepository = PexelsMediaRepository(api: apiClient)
    }
}
