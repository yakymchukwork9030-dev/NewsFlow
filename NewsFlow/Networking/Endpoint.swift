//
//  Endpoint.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import Foundation

enum Endpoint {
    case topHeadlines(category: NewsCategory?, page: Int)
    case search(query: String, page: Int)
    
    private var baseUrl: String {
        "https://newsapi.org"
    }
    
    private var path: String {
        switch self {
        case .topHeadlines:
            return "/v2/top-headlines"
        case .search:
            return "/v2/everything"
        }
    }
        
        private var queryItems: [URLQueryItem] {
            switch self {
            case .topHeadlines(let category, let page):
                var items = [
                    URLQueryItem(name: "country", value: "us"),
                    URLQueryItem(name: "page", value: String(page)),
                    URLQueryItem(name: "pageSize", value: "20")
                ]
                if let category = category {
                    items.append(
                        URLQueryItem(name: "category", value: category.rawValue)
                    )
                }
                return items
                
            case .search(let query, let page):
                
                return [
                    URLQueryItem(name: "q", value: query),
                    URLQueryItem(name: "language", value: "en"),
                    URLQueryItem(name: "sortBy", value: "publishedAt"),
                    URLQueryItem(name: "page", value: String(page)),
                    URLQueryItem(name: "pageSize", value: "20")

                ]
        }
    }
    
    var url: URL? {
        var components = URLComponents(
            string: baseUrl + path
        )
        components?.queryItems = queryItems
        
        return components?.url
    }
}


