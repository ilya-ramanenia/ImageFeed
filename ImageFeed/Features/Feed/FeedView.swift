//
//  FeedView.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel: FeedViewModel
    @Namespace private var zoom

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
                FullscreenPhotoView(item: item)
                    .zoomTransition(id: item.id, in: zoom)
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
                        FeedCell(item: item, zoom: zoom)
                    }
                    .buttonStyle(.plain)
                    .onAppear { viewModel.onItemAppear(item, in: session) }
                }
            }
            .padding(8)

            if state.isLoadingMore {
                ProgressView()
                    .padding()
            } else if state.error != nil {
                errorState(session)
            }
        }
        .refreshable { await viewModel.reload(session) }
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

extension View {
    // system zoom from the cell. same id + namespace. iOS 16 is a push
    @ViewBuilder
    func zoomSource(id: String, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func zoomTransition(id: String, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            self
        }
    }
}
