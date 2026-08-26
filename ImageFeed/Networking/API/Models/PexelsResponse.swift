//
//  PexelsResponse.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

struct PexelsResponse: Decodable {
    let page: Int
    let perPage: Int
    let photos: [PexelsPhoto]
    let totalResults: Int
    let nextPage: String?

    enum CodingKeys: String, CodingKey {
        case page
        case perPage = "per_page"
        case photos
        case totalResults = "total_results"
        case nextPage = "next_page"
    }
}

struct PexelsPhoto: Decodable {
    let id: Int
    let width: Int
    let height: Int
    let alt: String?
    let src: PexelsPhotoSource
}

struct PexelsPhotoSource: Decodable {
    let medium: String
    let large2x: String
}
