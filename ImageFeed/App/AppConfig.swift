//
//  AppConfig.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

enum AppConfig {
    static var apiKey: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PEXELS_API_KEY") as? String,
              !value.isEmpty else {
            fatalError("PEXELS_API_KEY is missing")
        }

        return value
    }
}
