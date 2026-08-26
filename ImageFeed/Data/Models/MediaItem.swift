//
//  MediaItem.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

struct MediaItem: Identifiable, Hashable {
    // ForEach row id. Pexels can repeat a photo on the same page
    // page-index is the row. photo id can repeat
    let id: String
    let gridURL: URL
    let fullscreenURL: URL
    let alt: String
    let width: Int
    let height: Int

    // cell height comes from the photo size, so the row doesn't jump when the image loads
    var aspectRatio: Double {
        guard width > 0, height > 0 else { return 1 }
        return Double(width) / Double(height)
    }
}
