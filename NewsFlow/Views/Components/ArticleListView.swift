//
//  ArticleListView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 06.12.2026.
//

import SwiftUI
import SwiftData

@MainActor
struct ArticleListView: View {

    let articles: [Article]

    @Environment(\.modelContext)
    private var modelContext

    @Query
    private var favorites: [FavoriteArticle]

    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {

        let favoriteURLs = Set(
            favorites.map { $0.articleURL }
        )

        List(articles) { article in
            ArticleRowView(
                article: article,
                isFavorite: favoriteURLs.contains(article.id),
                onFavoriteTap: {
                    toggleFavorite(article)
                }
            )
        }
        .listStyle(.plain)
        .alert("Something went wrong",isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Favorites

    private func toggleFavorite(_ article: Article) {

        let storage = FavoritesStorage(modelContext: modelContext)

        do {
            try storage.toggle(article: article)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
