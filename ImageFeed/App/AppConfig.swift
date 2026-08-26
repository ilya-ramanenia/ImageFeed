//
//  AppConfig.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import UIKit

enum AppConfig {
    // load extra pages ahead so the spinner at the bottom almost never shows
    static let feedPageSize = 30
    static let minLoadedPages = 2

    // two columns, 8pt around the grid and 8pt between cells
    // estimated from the screen, not measured from a cell
    // decode at cell width. we drop this if memory is high
    static var gridImageWidth: CGFloat {
        (UIScreen.main.bounds.width - 24) / 2
    }

    static var fullscreenImageWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    // in-flight prefetch image loads, not threads. Nuke default 2
    // Nuke pipeline still has its own data queue (6) for visible cells
    static let imagePrefetchConcurrent = 2

    // wipe disk + memory on launch so a test starts clean
#if DEBUG
    static let clearCachesOnLaunch = true
    // one of these, not both. nil = off
    static let hardSyntheticScroll: TimeInterval? = nil // ran tests with value 2
    static let longFingerScroll: TimeInterval? = nil // ran tests with value 5
#endif

    static var apiKey: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PEXELS_API_KEY") as? String,
              !value.isEmpty else {
            fatalError("PEXELS_API_KEY is missing")
        }

        return value
    }
}
