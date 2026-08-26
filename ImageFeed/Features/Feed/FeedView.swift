//
//  FeedView.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel: FeedViewModel

    init(viewModel: FeedViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // keep the feed on screen (hidden) so its scroll position survives search
                // search is a new list every time, throw it away when the query is cleared
                sessionContent(.feed)
                    .opacity(viewModel.isSearching ? 0 : 1)
                    .allowsHitTesting(!viewModel.isSearching)

                if viewModel.isSearching {
                    sessionContent(.search)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Feed")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.query)
            .navigationDestination(for: MediaItem.self) { item in
                // system push. zoom is iOS 18, not this pass
                FullscreenPhotoView(item: item)
            }
        }
        .task {
            await viewModel.loadFeedIfNeeded()
        }
        .task(id: viewModel.query) {
            await viewModel.onQueryChanged()
        }
    }

    @ViewBuilder
    private func sessionContent(_ session: FeedViewModel.Session) -> some View {
        let state = viewModel.state(for: session)

        if !state.items.isEmpty {
            grid(session, state: state)
        } else if state.isLoading {
            ProgressView()
        } else if state.error != nil {
            errorState(session)
        } else if session == .search {
            Text("No results")
                .foregroundStyle(.secondary)
        } else {
            ProgressView()
        }
    }

    private func grid(_ session: FeedViewModel.Session, state: FeedViewModel.PagingState) -> some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(state.items) { item in
                    NavigationLink(value: item) {
                        FeedCell(item: item)
                    }
                    .buttonStyle(.plain)
                    .onAppear { viewModel.onItemAppear(item, in: session) }
                }
            }
#if DEBUG
            .launchScrollTargets()
#endif
            .padding(8)

            if state.isLoadingMore {
                ProgressView()
                    .padding()
            } else if state.error != nil {
                errorState(session)
            }
        }
        .refreshable { await viewModel.reload(session) }
#if DEBUG
        .launchScroll(enabled: session == .feed, items: { viewModel.feed.items })
#endif
    }

    private func errorState(_ session: FeedViewModel.Session) -> some View {
        VStack(spacing: 12) {
            Text("Couldn't load")
                .foregroundStyle(.secondary)
            Button("Try Again") {
                Task { await viewModel.retry(session) }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}
