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

    // MARK: - Properties

    let articles: [Article]

    var nextPage: Int? = nil
    var isLoadingMore = false
    var paginationError: String? = nil

    var onLoadMore: (@MainActor () async -> Void)? = nil

    @Environment(\.modelContext)
    private var modelContext

    @Query
    private var favorites: [FavoriteArticle]

    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedArticle: Article?

    // MARK: - Body

    var body: some View {

        let favoriteURLs = Set(
            favorites.map { $0.articleURL })

        List {

            ForEach(articles) { article in

                ArticleRowView(
                    article: article,
                    isFavorite: favoriteURLs.contains(article.id),
                    onFavoriteTap: {
                        toggleFavorite(article)
                    },
                    onArticleTap: {
                        openArticle(article)
                    }
                )
            }

            if let page = nextPage,
               let onLoadMore {
                paginationFooter( page: page, onLoadMore: onLoadMore)
            }
        }
        .listStyle(.plain)
        .scrollBounceBehavior(.always)
        .fullScreenCover(item: $selectedArticle) { article in

            SafariView(url: article.url)
                .ignoresSafeArea()
        }
        .alert("Something went wrong",isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    // MARK: - Open Article

    private func openArticle(_ article: Article) {

        guard let scheme = article.url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              let host = article.url.host,
              !host.isEmpty else {

            errorMessage = "Invalid article URL"
            showError = true

            return
        }

        selectedArticle = article
    }
    // MARK: - Pagination Footer

    private func paginationFooter(page: Int,onLoadMore: @escaping @MainActor () async -> Void) -> some View {

        VStack(spacing: 12) {

            if isLoadingMore {

                ProgressView()

            } else if let paginationError {

                Text(paginationError)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button("Try Again") {

                    Task {
                        await onLoadMore()
                    }
                }
                .buttonStyle(.bordered)

            } else {

                Text("Load more news")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .listRowSeparator(.hidden)
        .task(id: page) {

            if paginationError == nil {
                await onLoadMore()
            }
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
