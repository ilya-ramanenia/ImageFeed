//
//  MediaItem.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

struct MediaItem: Identifiable {
    let id: Int
    // TODO: split grid vs fullscreen URLs when the image pipeline lands
    let imageURL: URL
    let alt: String
    let width: Int
    let height: Int

    // layout uses original width/height so the cell doesn't jump when the bitmap arrives
    var aspectRatio: Double {
        guard width > 0, height > 0 else { return 1 }
        return Double(width) / Double(height)
    }
}
