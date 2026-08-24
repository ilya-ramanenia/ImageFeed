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
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                ForEach(viewModel.items) { item in
                    // Temporary: AsyncImage is enough for the first iteration.
                    // TODO: Remove AsyncImage
                    AsyncImage(url: item.imageURL) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(height: 180)
                    .clipped()
                }
            }
            .padding()
        }
        .task {
            await viewModel.load()
        }
    }
}
