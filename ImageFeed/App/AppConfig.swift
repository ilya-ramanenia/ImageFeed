//
//  AppConfig.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

enum AppConfig {
    // metadata is cheap: keep a buffer so the page spinner almost never shows
    static let feedPageSize = 30
    static let minLoadedPages = 2
    // TODO: after Instruments, expose image pipeline knobs (downsample size, cache limits, max concurrent)

    static var apiKey: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PEXELS_API_KEY") as? String,
              !value.isEmpty else {
            fatalError("PEXELS_API_KEY is missing")
        }

        return value
    }
}
