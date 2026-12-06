//
//  NewsResponse.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import Foundation

import Foundation

struct NewsResponse: Decodable {

    let status: String
    let totalResults: Int
    let articles: [Article]
    let receivedArticleCount: Int

    private enum CodingKeys: String, CodingKey {
        case status
        case totalResults
        case articles
    }
    init(from decoder: Decoder) throws {

        let container = try decoder.container(keyedBy: CodingKeys.self)

        status = try container.decode(String.self,forKey: .status)

        totalResults = try container.decode(Int.self,forKey: .totalResults)

        let decodedArticles = try container.decode([DecodedArticle].self,forKey: .articles)
        
        receivedArticleCount = decodedArticles.count

        let validArticles = decodedArticles.compactMap {
            try? $0.result.get()
        }

        if validArticles.isEmpty,
           let first = decodedArticles.first,
           case .failure(let error) = first.result {

            throw error
        }
        
        articles = validArticles

     
    }

    private struct DecodedArticle: Decodable {

        let result: Result<Article, Error>

        init(from decoder: Decoder) {

            do {
                result = .success(try Article(from: decoder))
            } catch {
                result = .failure(error)

            }
        }
    }
}
