import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {


    private(set) var articles: [Article] = []
    private(set) var state: ViewState = .idle

    var searchText: String = ""


    private(set) var currentPage = 0
    private(set) var hasMorePages = true
    private(set) var isLoadingMore = false
    private(set) var isLoadingFirstPage = false
    private(set) var paginationError: String?

    private let pageSize = 20
    private let maximumResults = 100

    @ObservationIgnored
    private var activeRequestID = UUID()

    private let newsService: any NewsServiceProtocol
    private var loadedQuery: String?


    init(newsService: any NewsServiceProtocol) {
        self.newsService = newsService
    }

    // MARK: - Next Page

    var nextPage: Int? {

        guard state == .content,
              currentPage > 0,
              loadedQuery == searchText,
              hasMorePages,
              !isLoadingFirstPage else { return nil }

        return currentPage + 1
    }

    // MARK: - Initial Load

    func loadNews(query: String,isRefresh: Bool = false) async {

        guard !Task.isCancelled, query == searchText else { return }

        let requestID = UUID()
        activeRequestID = requestID

        isLoadingMore = false
        isLoadingFirstPage = true
        paginationError = nil

        defer {
            if requestID == activeRequestID { isLoadingFirstPage = false }}
        
        let keepsContent =
            isRefresh &&
            loadedQuery == query &&
            (state == .content || state == .empty)

        if !keepsContent {
            state = .loading
        }

        do {
            let trimmedQuery = query.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            if !trimmedQuery.isEmpty && !isRefresh {
                try await Task.sleep(for: .milliseconds(400))
            }

            try Task.checkCancellation()
            guard query == searchText, requestID == activeRequestID else { return }

            let response = try await fetchNews(query: query,page: 1)

            try Task.checkCancellation()

            guard query == searchText,requestID == activeRequestID else { return }
            
            articles = []

            appendUniqueArticles(response.articles)

            updatePagination(response: response,page: 1)
            
            loadedQuery = query

            state = articles.isEmpty ? .empty : .content

        } catch is CancellationError {

            guard requestID == activeRequestID, query == searchText else { return }

            if state == .loading {
                state = .idle
            }

            return

        } catch {

            guard !Task.isCancelled,
                  query == searchText,
                  requestID == activeRequestID else { return }

            if !keepsContent {
                state = .error(error.localizedDescription)
            }
        }
    }

    // MARK: - Refresh

    func refresh() async {

        await loadNews(query: searchText, isRefresh: true)
    }

    // MARK: - Load More

    func loadMore() async {

        guard !Task.isCancelled,
              !isLoadingMore,
              let page = nextPage else { return }

        let query = searchText
        let requestID = activeRequestID

        isLoadingMore = true
        paginationError = nil

        defer {
            if requestID == activeRequestID {
                isLoadingMore = false
            }
        }

        do {
            let response = try await fetchNews( query: query, page: page)

            try Task.checkCancellation()

            guard requestID == activeRequestID,
                  query == searchText else { return }

            appendUniqueArticles(response.articles)

            updatePagination(response: response, page: page)

        } catch is CancellationError {
            return
            
        } catch {

            guard !Task.isCancelled,
                  requestID == activeRequestID,
                  query == searchText else {
                return
            }
            paginationError = error.localizedDescription
        }
    }

    // MARK: - Fetch News

    private func fetchNews(query: String, page: Int) async throws -> NewsResponse {

        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedQuery.isEmpty {

            return try await newsService.fetchTopHeadlines( category: nil, page: page)

        } else {
            return try await newsService.searchNews( query: trimmedQuery, page: page)
        }
    }

    // MARK: - Update Pagination

    private func updatePagination( response: NewsResponse, page: Int) {
        currentPage = page

        let availableResults = min( response.totalResults, maximumResults)

        hasMorePages = response.receivedArticleCount > 0 && currentPage * pageSize < availableResults
        print("📄 Current page: \(currentPage)")
        print("🌍 Total results: \(response.totalResults)")
        print("📦 Received: \(response.receivedArticleCount)")
        print("✅ Decoded: \(response.articles.count)")
        print("📰 Total loaded: \(articles.count)")
        print("➡️ Has more pages: \(hasMorePages)")
    }
    
    // MARK: - Remove Duplicates

    private func appendUniqueArticles(_ newArticles: [Article]) {

        var existingIDs = Set(articles.map(\.id))

        let uniqueArticles = newArticles.filter {
            existingIDs.insert($0.id).inserted
        }

        articles.append(contentsOf: uniqueArticles)
    }
}
