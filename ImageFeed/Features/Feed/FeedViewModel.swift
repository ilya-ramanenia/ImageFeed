//
//  FeedViewModel.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Combine
import Foundation
import os

private let searchDebounceDelayDefault = Duration.milliseconds(400)

@MainActor
final class FeedViewModel: ObservableObject {
    enum Session {
        case feed
        case search
    }

    struct PagingState {
        var items: [MediaItem] = []
        var page = 1
        var hasMore = true
        var isLoading = false
        var isLoadingMore = false
        var error: Error?
    }

    // two lists: search does not replace the feed or its scroll
    // search is thrown away when the query is cleared, not kept as a tab
    @Published var query = ""
    @Published private(set) var feed = PagingState()
    @Published private(set) var search = PagingState()

    var isSearching: Bool {
        !trimmedQuery.isEmpty
    }

    private let repository: MediaRepository
    private let imagePrefetcher: ImagePrefetching
    // wait until typing pauses, not every keystroke
    private let searchDebounceDelay: Duration

    init(repository: MediaRepository, imagePrefetcher: ImagePrefetching = FeedImagePrefetcher(), searchDebounceDelay: Duration = searchDebounceDelayDefault) {
        self.repository = repository
        self.imagePrefetcher = imagePrefetcher
        self.searchDebounceDelay = searchDebounceDelay
    }

    func state(for session: Session) -> PagingState {
        session == .feed ? feed : search
    }

    func loadFeedIfNeeded() async {
        guard feed.items.isEmpty, !feed.isLoading else { return }
        await reload(.feed)
    }

    func onQueryChanged() async {
        // empty query: keep the feed, drop search
        guard isSearching else {
            imagePrefetcher.stop()
            search = PagingState()
            return
        }
        try? await Task.sleep(for: searchDebounceDelay)
        guard !Task.isCancelled else { return }
        await reload(.search)
    }

    func reload(_ session: Session) async {
        // new list. old prefetch is for photos we are about to drop
        imagePrefetcher.stop()
        modify(session) {
            $0.isLoading = true
            $0.error = nil
        }

        do {
            let mediaPage = try await fetch(session, page: 1)
            modify(session) {
                $0.items = mediaPage.items
                $0.page = 1
                $0.hasMore = mediaPage.hasMore
                $0.isLoading = false
            }
            imagePrefetcher.prefetch(mediaPage.items)
            AppLog.feed.debug("\(String(describing: session), privacy: .public) page 1 items=\(mediaPage.items.count, privacy: .public)")
            await fillAhead(session)
        } catch is CancellationError {
            modify(session) { $0.isLoading = false }
        } catch {
            modify(session) {
                $0.isLoading = false
                $0.error = error
            }
            AppLog.feed.error("\(String(describing: session), privacy: .public) page 1 failed \(error.localizedDescription, privacy: .public)")
        }
    }

    func loadMore(_ session: Session) async {
        let current = state(for: session)
        guard !current.isLoading, !current.isLoadingMore, current.error == nil, current.hasMore else { return }

        modify(session) { $0.isLoadingMore = true }
        defer { modify(session) { $0.isLoadingMore = false } }

        let next = current.page + 1
        do {
            let mediaPage = try await fetch(session, page: next)
            modify(session) {
                $0.items.append(contentsOf: mediaPage.items)
                $0.page = next
                $0.hasMore = mediaPage.hasMore
            }
            // keep prefetch for the last page (user may still be there), drop the rest
            let leftover = Array(current.items.dropLast(AppConfig.feedPageSize))
            if !leftover.isEmpty {
                imagePrefetcher.stop(leftover)
            }
            imagePrefetcher.prefetch(mediaPage.items)
            AppLog.feed.debug("\(String(describing: session), privacy: .public) page \(next, privacy: .public) +\(mediaPage.items.count, privacy: .public)")
        } catch is CancellationError {
            return
        } catch {
            modify(session) { $0.error = error }
            AppLog.feed.error("\(String(describing: session), privacy: .public) page \(next, privacy: .public) failed \(error.localizedDescription, privacy: .public)")
        }
    }

    func retry(_ session: Session) async {
        modify(session) { $0.error = nil }
        if state(for: session).items.isEmpty {
            await reload(session)
        } else {
            await loadMore(session)
        }
    }

    func onItemAppear(_ item: MediaItem, in session: Session) {
        let current = state(for: session)
        guard current.error == nil, current.hasMore else { return }
        guard let index = current.items.firstIndex(where: { $0.id == item.id }) else { return }
        // next page when one page of items is left, not when the spinner hits the screen
        guard current.items.count - index <= AppConfig.feedPageSize else { return }
        Task { await loadMore(session) }
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // pages are cheap json — keep N of them loaded, no scheduler
    private func fillAhead(_ session: Session) async {
        while true {
            let current = state(for: session)
            guard current.hasMore,
                  current.error == nil,
                  current.items.count < AppConfig.feedPageSize * AppConfig.minLoadedPages else {
                return
            }
            await loadMore(session)
        }
    }

    private func fetch(_ session: Session, page: Int) async throws -> MediaPage {
        switch session {
        case .feed:
            return try await repository.curated(page: page)
        case .search:
            return try await repository.search(query: trimmedQuery, page: page)
        }
    }

    private func modify(_ session: Session, _ update: (inout PagingState) -> Void) {
        switch session {
        case .feed: update(&feed)
        case .search: update(&search)
        }
    }
}
