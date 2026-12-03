//
//  HomeViewModel.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {


    private(set) var articles: [Article] = []
    private(set) var state: ViewState = .idle

    private let newsService: any NewsServiceProtocol


    init(newsService: any NewsServiceProtocol) {
        self.newsService = newsService
    }

    // MARK: - Methods

    func loadNews() async {

        guard state != .loading else { return }

        state = .loading

        do {
            let response = try await newsService.fetchTopHeadlines(
                category: nil,
                page: 1
            )

            try Task.checkCancellation()

            articles = response.articles
            state = articles.isEmpty ? .empty : .content

        } catch is CancellationError {

            state = articles.isEmpty ? .idle : .content

        } catch {

            state = .error(error.localizedDescription)
        }
    }
}
