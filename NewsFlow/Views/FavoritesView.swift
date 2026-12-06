//
//  FavoritesView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import SwiftUI
import SwiftData

@MainActor
struct FavoritesView: View {

    @Query(sort: \FavoriteArticle.savedAt,order: .reverse)
    
    private var favorites: [FavoriteArticle]

    var body: some View {

        NavigationStack {
            content
                .navigationTitle("Favorites")
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {

        if articles.isEmpty {

            ContentUnavailableView(
                "No Favorites",
                systemImage: "heart",
                description: Text("Your saved articles will appear here."))

        } else {

            ArticleListView(articles: articles)
        }
    }

    private var articles: [Article] {
        favorites.compactMap {
            $0.toArticle()
        }
    }
}
