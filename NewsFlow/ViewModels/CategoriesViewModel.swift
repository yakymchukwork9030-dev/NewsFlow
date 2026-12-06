//
//  CategoriesViewModel.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 06.12.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class CategoriesViewModel {

    private(set) var articles: [Article] = []
    private(set) var state: ViewState = .idle

    var selectedCategory: NewsCategory = .general


    private(set) var currentPage = 0
    private(set) var hasMorePages = true
    private(set) var isLoadingMore = false
    private(set) var isLoadingFirstPage = false
    private(set) var paginationError: String?

    private let pageSize = 20
    private let maximumResults = 100

    private var loadedCategory: NewsCategory?

    @ObservationIgnored
    private var activeRequestID = UUID()

    private let newsService: any NewsServiceProtocol

    init(newsService: any NewsServiceProtocol) {
        self.newsService = newsService
    }

    // MARK: - Next Page

    var nextPage: Int? {

        guard state == .content,
              currentPage > 0,
              loadedCategory == selectedCategory,
              hasMorePages,
              !isLoadingFirstPage else {
            return nil
        }

        return currentPage + 1
    }

    func loadNews( category: NewsCategory, isRefresh: Bool = false) async {

        guard !Task.isCancelled,category == selectedCategory else { return }

        let requestID = UUID()
        activeRequestID = requestID
        
        isLoadingMore = false
        isLoadingFirstPage = true
        paginationError = nil
        
        defer {
            if requestID == activeRequestID {
                isLoadingFirstPage = false
            }
        }

        let keepsContent =
            isRefresh &&
            loadedCategory == category &&
            (state == .content || state == .empty)

        if !keepsContent {
            state = .loading
        }

        do {

            let response = try await newsService.fetchTopHeadlines(
                category: category,
                page: 1
            )

            try Task.checkCancellation()

            guard category == selectedCategory,requestID == activeRequestID else { return }
            articles = []

            appendUniqueArticles(response.articles)

            updatePagination( response: response, page: 1)

            loadedCategory = category

            state = articles.isEmpty ? .empty : .content

        } catch is CancellationError {

            guard requestID == activeRequestID, category == selectedCategory else { return }

            if state == .loading {
                state = .idle
            }

            return

        } catch {

            guard !Task.isCancelled, category == selectedCategory, requestID == activeRequestID else { return }

            if !keepsContent {
                state = .error(error.localizedDescription)
            }
        }
    }

    // MARK: - Refresh

    func refresh() async {

        await loadNews( category: selectedCategory, isRefresh: true )
    }

    // MARK: - Load More

    func loadMore() async {

        guard !Task.isCancelled,
              !isLoadingMore,
              let page = nextPage else { return }

        let category = selectedCategory
        let requestID = activeRequestID

        isLoadingMore = true
        paginationError = nil

        defer {
            if requestID == activeRequestID {
                isLoadingMore = false
            }
        }

        do {

            let response = try await newsService.fetchTopHeadlines(
                category: category,
                page: page
            )

            try Task.checkCancellation()

            guard category == selectedCategory,
                  requestID == activeRequestID else {
                return
            }

            appendUniqueArticles(response.articles)

            updatePagination( response: response, page: page)

        } catch is CancellationError {

            return

        } catch {

            guard !Task.isCancelled,
                  category == selectedCategory,
                  requestID == activeRequestID else {
                return
            }

            paginationError = error.localizedDescription
        }
    }

    // MARK: - Update Pagination

    private func updatePagination(
        response: NewsResponse,
        page: Int
    ) {

        currentPage = page

        let availableResults = min(
            response.totalResults,
            maximumResults
        )

        hasMorePages = response.receivedArticleCount > 0 && currentPage * pageSize < availableResults

    }

    // MARK: - Remove Duplicates

    private func appendUniqueArticles(_ newArticles: [Article]) {

        var existingIDs = Set(
            articles.map(\.id)
        )

        let uniqueArticles = newArticles.filter {
            existingIDs.insert($0.id).inserted
        }

        articles.append(contentsOf: uniqueArticles)
    }
}
