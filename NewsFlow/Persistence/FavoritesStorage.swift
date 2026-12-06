//
//  FavoritesStorage.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 06.12.2026.
//

import Foundation
import SwiftData

@MainActor
final class FavoritesStorage {

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private func findFavorite(articleURL: String) throws -> FavoriteArticle? {

        var descriptor = FetchDescriptor<FavoriteArticle>(
            predicate: #Predicate<FavoriteArticle> {
                $0.articleURL == articleURL
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    func isFavorite(article: Article) throws -> Bool {

        let favorite = try findFavorite(articleURL: article.url.absoluteString)

        return favorite != nil
    }

    func add(article: Article) throws {

        guard try !isFavorite(article: article) else { return }

        let favorite = FavoriteArticle(article: article)

        modelContext.insert(favorite)

        try saveChanges()
    }
    
    func remove(article: Article) throws {

        guard let favorite = try findFavorite(articleURL: article.url.absoluteString) else { return }

        modelContext.delete(favorite)

        try saveChanges()
    }

    func toggle(article: Article) throws {

        if try isFavorite(article: article) {
            try remove(article: article)
        } else {
            try add(article: article)
        }
    }

    private func saveChanges() throws {

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    func fetchAll() throws -> [FavoriteArticle] {

        let descriptor = FetchDescriptor<FavoriteArticle>(
            sortBy: [
                SortDescriptor(
                    \FavoriteArticle.savedAt,
                    order: .reverse
                )
            ]
        )

        return try modelContext.fetch(descriptor)
    }
}
