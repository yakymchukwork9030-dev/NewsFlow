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

    private let newsService: any NewsServiceProtocol

    init(newsService: any NewsServiceProtocol) {
        self.newsService = newsService
    }

    func loadNews(category: NewsCategory) async {

        guard !Task.isCancelled, category == selectedCategory else { return }
        
        state = .loading

        do {
            let response = try await newsService.fetchTopHeadlines( category: category, page: 1)

            try Task.checkCancellation()

            guard category == selectedCategory else { return }

            articles = response.articles

            state = articles.isEmpty ? .empty : .content

        } catch is CancellationError {
            
            return

        } catch {

            guard !Task.isCancelled, category == selectedCategory else { return }

            state = .error(error.localizedDescription)
        }
    }
}
