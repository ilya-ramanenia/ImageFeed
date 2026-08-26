//
//  AppContainer.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Nuke
import os
import Foundation

struct AppContainer {
    let mediaRepository: MediaRepository

    init() {
        // default pipeline: HTTP URLCache on Nuke's session, not URLSession.shared
#if DEBUG
        ImagePipeline.Configuration.isSignpostLoggingEnabled = true
#endif
#if DEBUG
        if AppConfig.clearCachesOnLaunch {
            ImagePipeline.shared.cache.removeAll()
            DataLoader.sharedUrlCache.removeAllCachedResponses()
            URLCache.shared.removeAllCachedResponses()
            AppLog.image.debug("caches cleared")
        }
#endif

        let networkClient = URLSessionNetworkClient()
        let apiClient = PexelsAPIClient(networkClient: networkClient, apiKey: AppConfig.apiKey)
        mediaRepository = PexelsMediaRepository(api: apiClient)
    }
}
