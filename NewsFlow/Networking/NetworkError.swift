//
//  NetworkError.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation

enum NetworkError: LocalizedError {

    case invalidURL
    case missingAPIKey
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case transportError(Error)

    var errorDescription: String? {
        switch self {

        case .invalidURL:
            return "Invalid URL"

        case .missingAPIKey:
            return "API key is missing"

        case .invalidResponse:
            return "Invalid server response"

        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"

        case .decodingError:
            return "Failed to decode news data"

        case .transportError:
            return "Network connection failed∫"
        }
    }
}
