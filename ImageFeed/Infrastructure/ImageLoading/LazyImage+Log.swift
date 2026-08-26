//
//  LazyImage+Log.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

import Nuke
import NukeUI
import os
import SwiftUI

extension LazyImage {
    func logLoad(id: String) -> Self {
        onStart { _ in
            AppLog.image.debug("gray \(id, privacy: .public)")
        }
        .onCompletion { result in
            switch result {
            case .success(let response) where response.cacheType != .memory:
                let source = response.cacheType == .disk ? "disk" : "net"
                AppLog.image.debug("ready \(id, privacy: .public) \(source, privacy: .public)")
            case .failure(let error):
                AppLog.image.error("fail \(id, privacy: .public) \(error.localizedDescription, privacy: .public)")
            default:
                break
            }
        }
    }
}
