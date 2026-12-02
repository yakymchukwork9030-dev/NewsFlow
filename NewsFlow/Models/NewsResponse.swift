//
//  NewsResponse.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import Foundation

struct NewsResponse: Decodable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}
