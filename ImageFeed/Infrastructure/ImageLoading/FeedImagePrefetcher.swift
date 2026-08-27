//
//  FeedImagePrefetcher.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

import Nuke
import os

// Nuke lives here, not in the feed.
// the view model only has photos. this type starts and stops prefetch
//
// why: we want the next cells ready in memory, without the feed talking to Nuke
// we decode the small image now so the cell is not gray
// the queue is small and low priority so on-screen cells go first
// if a cell needs the same photo, it joins this download and goes first
// stop() drops all prefetch we started. stop(items) drops that batch
// a cell still on screen keeps its download
protocol ImagePrefetching: AnyObject {
    func prefetch(_ items: [MediaItem])
    func stop(_ items: [MediaItem])
    func stop()
}

final class FeedImagePrefetcher: ImagePrefetching {
    private let prefetcher = ImagePrefetcher(destination: .memoryCache, maxConcurrentRequestCount: AppConfig.imagePrefetchConcurrent)

    func prefetch(_ items: [MediaItem]) {
        AppLog.image.debug("prefetch \(items.count, privacy: .public)")
        prefetcher.startPrefetching(with: items.map(ImageRequests.grid))
    }

    func stop(_ items: [MediaItem]) {
        prefetcher.stopPrefetching(with: items.map(ImageRequests.grid))
    }

    func stop() {
        prefetcher.stopPrefetching()
    }
}
