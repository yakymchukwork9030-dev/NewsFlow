import SwiftUI

@MainActor
struct HomeView: View {

    @State private var viewModel: HomeViewModel
    @State private var retryCount = 0

    private struct LoadTrigger: Equatable {
        let query: String
        let retryCount: Int
    }

    init(newsService: any NewsServiceProtocol) {
        _viewModel = State( initialValue: HomeViewModel(newsService: newsService))
    }
    var body: some View {

        @Bindable var viewModel = self.viewModel

        let trigger = LoadTrigger(
            query: viewModel.searchText,
            retryCount: retryCount
        )

        NavigationStack {
            content
                .navigationTitle("News")
                .searchable(
                    text: $viewModel.searchText,
                    prompt: "Search news"
                )
        }
        .task(id: trigger) {
            await viewModel.loadNews(query: trigger.query)
        }
    }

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
                systemImage: "magnifyingglass",
                description: Text("No articles found.")
            )

        case .error(let message):
            errorView(message: message)
        }
    }

    private var articlesList: some View {
        List(viewModel.articles) { article in
            ArticleRowView(article: article)
        }
        .listStyle(.plain)
    }

    // MARK: - Error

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
                retryCount += 1
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
