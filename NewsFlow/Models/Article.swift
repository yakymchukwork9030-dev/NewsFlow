//
//  Article.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import Foundation

struct Article: Decodable, Identifiable {
    
    var id: String{
        url.absoluteString
    }
    
    let autor: String?
    let title: String
    let description: String?
    let url: URL
    let urlToImage: URL?
    let publishedAt: Date
    let content: String?
    let source: Source
}
