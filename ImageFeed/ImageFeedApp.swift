//
//  ImageFeedApp.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import SwiftUI

@main
struct ImageFeedApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            FeedView(viewModel: FeedViewModel(repository: container.mediaRepository))
        }
    }
}
