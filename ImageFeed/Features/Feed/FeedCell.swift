//
//  FeedCell.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 25/08/2026.
//

import SwiftUI

struct FeedCell: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // TODO: replace AsyncImage with Nuke LazyImage + downsample to cell pixel size
            AsyncImage(url: item.imageURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    Color.secondary.opacity(0.12)
                }
            }
            .aspectRatio(item.aspectRatio, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(item.alt)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }
}
