import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {

    private(set) var articles: [Article] = []
    private(set) var state: ViewState = .idle

    var searchText: String = ""

    private let newsService: any NewsServiceProtocol

    init(newsService: any NewsServiceProtocol) {
        self.newsService = newsService
    }

    // MARK: - Func

    func loadNews(query: String) async {

        guard !Task.isCancelled,
              query == searchText else { return }

        let trimmedQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        state = .loading

        do {
            let response: NewsResponse

            if trimmedQuery.isEmpty {
                response = try await newsService.fetchTopHeadlines(category: nil, page: 1)

            } else {
                try await Task.sleep(for: .milliseconds(400))

                try Task.checkCancellation()
                guard query == searchText else { return }

                response = try await newsService.searchNews(query: trimmedQuery, page: 1)
            }

            try Task.checkCancellation()

            guard query == searchText else { return }

            articles = response.articles

            state = articles.isEmpty ? .empty : .content

        } catch is CancellationError {

            return

        } catch {

            guard !Task.isCancelled,
                  query == searchText else { return }

            state = .error(error.localizedDescription)
        }
    }
}
