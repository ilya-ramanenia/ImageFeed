//
//  NetworkClient.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 24/08/2026.
//

import Foundation

protocol NetworkClient {
    func send<T: Decodable>(_ request: URLRequest, responseType: T.Type) async throws -> T
}

enum NetworkError: Error {
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed(Error)
}
