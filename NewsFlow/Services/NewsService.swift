//
//  NewsService.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation

protocol NewsServiceProtocol {

    func fetchTopHeadlines(category: NewsCategory?, page: Int) async throws -> NewsResponse
    
    func searchNews(query: String,page: Int ) async throws -> NewsResponse
}


final class NewsService: NewsServiceProtocol {

    private let networkManager: NetworkManager

    init(networkManager: NetworkManager = NetworkManager()) {
        self.networkManager = networkManager
    }

    func fetchTopHeadlines(category: NewsCategory?,page: Int) async throws -> NewsResponse {

        let endpoint = Endpoint.topHeadlines(category: category,page: page)

        return try await networkManager.request(endpoint,as: NewsResponse.self)
    
    }


    func searchNews(query: String,page: Int) async throws -> NewsResponse {

        let endpoint = Endpoint.search(query: query,page: page)

        return try await networkManager.request(endpoint, as: NewsResponse.self)
        
    }
}
