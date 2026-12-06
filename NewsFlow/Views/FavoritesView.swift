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

    @Environment(\.modelContext)
    private var modelContext

    @Query(sort: \FavoriteArticle.savedAt,order: .reverse)
    private var favorites: [FavoriteArticle]

    @State private var articles: [Article] = []

    @State private var showError = false
    @State private var errorMessage = ""

    private let pageSize = 20

    @State private var visibleCount = 20

    private var visibleArticles: [Article] {

        Array(articles.prefix(visibleCount))
    }

    private var hasMorePages: Bool {

        visibleCount < articles.count
    }

    private var nextPage: Int? {

        guard hasMorePages else { return nil }

        return visibleCount / pageSize + 1
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ArticleListView(
                articles: visibleArticles,
                nextPage: nextPage,
                onLoadMore: {
                    loadMore()
                }
            )
            .overlay {

                if articles.isEmpty {

                    ContentUnavailableView( "No Favorites",
                        systemImage: "heart",
                        description: Text( "Your saved articles will appear here."))
                    .allowsHitTesting(false)
                }
            }
            .scrollBounceBehavior(.always)
            .refreshable { await refresh() }
            .navigationTitle("Favorites")
        }
        .onChange( of: favorites.map { $0.articleURL }, initial: true) { _, _ in

            articles = favorites.compactMap {
                $0.toArticle()
            }
        }
        .alert( "Something went wrong", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Load More

    private func loadMore() {

        guard hasMorePages else { return }
        visibleCount += pageSize
    }

    // MARK: - Refresh

    private func refresh() async {

        let storage = FavoritesStorage( modelContext: modelContext )

        do {
            let savedArticles = try storage.fetchAll()

            articles = savedArticles.compactMap {
                $0.toArticle()
            }

            visibleCount = pageSize

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
