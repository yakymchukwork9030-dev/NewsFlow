//
//  FavoriteArticle.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 06.12.2026.
//

import Foundation
import SwiftData

@Model
final class FavoriteArticle {

    @Attribute(.unique)
    var articleURL: String

    var title: String
    var author: String?
    var summary: String?
    var imageURL: String?
    var publishedAt: Date
    var content: String?
    var sourceID: String?
    var sourceName: String
    var savedAt: Date

    init(article: Article) {

        self.articleURL = article.url.absoluteString
        self.title = article.title
        self.author = article.author
        self.summary = article.description
        self.imageURL = article.urlToImage?.absoluteString
        self.publishedAt = article.publishedAt
        self.content = article.content
        self.sourceID = article.source.id
        self.sourceName = article.source.name
        self.savedAt = Date()
    }

    func toArticle() -> Article? {

        guard let url = URL(string: articleURL) else { return nil }

        return Article(
            author: author,
            title: title,
            description: summary,
            url: url,
            urlToImage: imageURL.flatMap {
                URL(string: $0)
            },
            publishedAt: publishedAt,
            content: content,
            source: Source(
                id: sourceID,
                name: sourceName
            )
        )
    }
}
