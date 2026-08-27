//
//  ImageRequests.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

import CoreGraphics
import Nuke
import UIKit

// Nuke lives here, not in the feed.
//
// we load the same photo in more than one place: the cell, prefetch, the fullscreen preview. Nuke will reuse the file only if the request looks the same (url + decode size). these helpers are that shared request

enum ImageRequests {
    
    // MARK: - Size contracts
    
    static func grid(_ item: MediaItem) -> ImageRequest {
        ImageRequest(url: item.gridURL, userInfo: thumbnail(width: AppConfig.gridImageWidth, aspectRatio: item.aspectRatio))
    }

    static func fullscreen(_ item: MediaItem) -> ImageRequest {
        ImageRequest(url: item.fullscreenURL, priority: .high, userInfo: thumbnail(width: AppConfig.fullscreenImageWidth, aspectRatio: item.aspectRatio))
    }
    
    // MARK: - Other

    // grid bitmap already in memory, used as the fullscreen placeholder
    static func cachedGridImage(_ item: MediaItem) -> UIImage? {
        ImagePipeline.shared.cache[grid(item)]?.image
    }
    
    
    // MARK: - Private

    // decode size for Nuke ThumbnailOptions
    private static func thumbnail(width: CGFloat, aspectRatio: Double) -> [ImageRequest.UserInfoKey: Any] {
        let height = aspectRatio > 0 ? width / CGFloat(aspectRatio) : width
        return [.thumbnailKey: ImageRequest.ThumbnailOptions(size: CGSize(width: width, height: height), unit: .points, contentMode: .aspectFit)]
    }
}
