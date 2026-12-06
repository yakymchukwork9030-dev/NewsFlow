//
//  NetworkManager.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation

final class NetworkManager {

    private let session: URLSession
    private let apiKey: String?

  
    init(session: URLSession = .shared, apiKey: String? = APIConfiguration.apiKey) {
        self.session = session
        self.apiKey = apiKey
    }

    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        
        guard let url = endpoint.url else {
            throw NetworkError.invalidURL
        }

        guard let apiKey, !apiKey.isEmpty else {
            throw NetworkError.missingAPIKey
        }

        var request = URLRequest(url: url)

        request.httpMethod = "GET"

        request.setValue(
            apiKey,
            forHTTPHeaderField: "X-Api-Key"
        )

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(
                for: request
            )
        } catch is CancellationError {
            throw CancellationError()

        } catch let error as URLError
            where error.code == .cancelled {
            throw CancellationError()

        } catch {
            throw NetworkError.transportError(error)
        }


        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(
                statusCode: httpResponse.statusCode
            )
        }

        try Task.checkCancellation()

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            return try decoder.decode(type, from: data)
        } catch {
            print("❌ Decoding error:", String(reflecting: error))
            throw NetworkError.decodingError(error)
        }
    }
}
