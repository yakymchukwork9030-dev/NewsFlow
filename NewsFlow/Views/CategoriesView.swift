//
//  CategoriesView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import SwiftUI

@MainActor
struct CategoriesView: View {

    @State private var viewModel: CategoriesViewModel
    @State private var retryCount = 0

    private struct LoadTrigger: Equatable {
        let category: NewsCategory
        let retryCount: Int
    }

    init(newsService: any NewsServiceProtocol) {
        _viewModel = State( initialValue: CategoriesViewModel(newsService: newsService))
    }

    var body: some View {

        let trigger = LoadTrigger(category: viewModel.selectedCategory,retryCount: retryCount)

        NavigationStack {
            VStack(spacing: 0) {
                categoriesBar
                content
                    .frame( maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Categories")
        }
        .task(id: trigger) {
            await viewModel.loadNews( category: trigger.category )
        }
    }

    // MARK: - Categories Bar
    private var categoriesBar: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 8) {
                ForEach(NewsCategory.allCases) { category in
                    categoryButton(category)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Category Button
    private func categoryButton(_ category: NewsCategory ) -> some View {

        let isSelected = viewModel.selectedCategory == category
        
        return Button {
            viewModel.selectedCategory = category
        } label: {
            Text(category.rawValue.capitalized)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .foregroundStyle( isSelected ? Color.white : Color.primary )
                .background {
                    Capsule()
                        .fill( isSelected ? Color.accentColor : Color.gray.opacity(0.15))
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits( isSelected ? .isSelected : [] )
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {

        switch viewModel.state {

        case .idle, .loading:
            ProgressView("Loading news...")
            
        case .content:
            articlesList

        case .empty:
            ArticleListView(articles: [])
                .overlay {
                    ContentUnavailableView( "No News",
                        systemImage: "newspaper",
                        description: Text(
                            "No articles available in this category."))
                    .allowsHitTesting(false)
                }
                .scrollBounceBehavior(.always)
                .refreshable { await viewModel.refresh()}

        case .error(let message):
            errorView(message: message)
        }
    }

    private var articlesList: some View {

        ArticleListView(
            articles: viewModel.articles,
            nextPage: viewModel.nextPage,
            isLoadingMore: viewModel.isLoadingMore,
            paginationError: viewModel.paginationError,
            onLoadMore: { await viewModel.loadMore()})
        .refreshable {
            await viewModel.refresh()
        }
    }
    // MARK: - Error View

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "exclamationmark.triangle")
        } description: {
            
            Text(message)
            
        } actions: {

            Button("Try Again") {
                retryCount += 1
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
