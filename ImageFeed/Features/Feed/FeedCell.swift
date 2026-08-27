//
//  FeedCell.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 25/08/2026.
//

import NukeUI
import SwiftUI

struct FeedCell: View {
    let item: MediaItem
    var zoom: Namespace.ID

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            LazyImage(request: ImageRequests.grid(item)) { state in
                if let image = state.image {
                    image.resizable().scaledToFill()
                } else {
                    Color.secondary.opacity(0.12)
                }
            }
            .logLoad(id: item.id)
            .aspectRatio(item.aspectRatio, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .zoomSource(id: item.id, in: zoom)

            Text(item.alt)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }
}
