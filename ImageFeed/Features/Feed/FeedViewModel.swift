//
//  FeedViewModel.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class FeedViewModel: ObservableObject {
    @Published private(set) var items: [MediaItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: Error?

    private let repository: MediaRepository

    init(repository: MediaRepository) {
        self.repository = repository
    }

    func load() async {
        guard !isLoading else { return }

        isLoading = true
        error = nil

        defer {
            isLoading = false
        }

        do {
            items = try await repository.loadFeed()
        } catch {
            self.error = error
        }
    }
}
