//
//  AppLog.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

import os

enum AppLog {
    static let feed = Logger(subsystem: "com.wired.ImageFeed", category: "feed")
    static let image = Logger(subsystem: "com.wired.ImageFeed", category: "image")
}
