//
//  HomeView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import SwiftUI

@MainActor
struct HomeView: View {
    @State private var viewModel: HomeViewModel

    init(newsService: any NewsServiceProtocol) {
        _viewModel = State(initialValue: HomeViewModel(newsService: newsService))
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("News")
        }
        .task {
            if viewModel.state == .idle {
                await viewModel.loadNews()
            }
        }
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
            ContentUnavailableView(
                "No News",
                systemImage: "newspaper",
                description: Text("No articles available.")
            )

        case .error(let message):
            errorView(message: message)
        }
    }

    // MARK: - Articles List

    private var articlesList: some View {
        List(viewModel.articles) { article in
            ArticleRowView(article: article)
        }
        .listStyle(.plain)
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        ContentUnavailableView {

            Label(
                "Something went wrong",
                systemImage: "exclamationmark.triangle"
            )

        } description: {

            Text(message)

        } actions: {

            Button("Try Again") {
                Task {
                    await viewModel.loadNews()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
