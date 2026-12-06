//
//  ArticleRowView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation
import SwiftUI

struct ArticleRowView: View {

    let article: Article
    let isFavorite: Bool
    let onFavoriteTap: () -> Void
    let onArticleTap: () -> Void

    var body: some View {

        HStack(alignment: .top, spacing: 12) {

            Button(action: onArticleTap) {

                HStack(alignment: .top, spacing: 12) {

                    articleImage

                    VStack(alignment: .leading, spacing: 6) {

                        Text(article.title)
                            .font(.headline)
                            .foregroundStyle(Color.primary)
                            .lineLimit(3)

                        if let description = article.description {

                            Text(description)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }

                        Text(article.source.name)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(Color.blue)

                        Text(
                            article.publishedAt,
                            format: .dateTime
                                .day()
                                .month(.abbreviated)
                                .year()
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .contentShape(Rectangle())
                .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.primary)

            favoriteButton
        }
        .padding(.vertical, 6)
    }

    // MARK: - Favorite Button

    private var favoriteButton: some View {

        Button(action: onFavoriteTap) {

            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 22))
                .foregroundStyle(isFavorite ? Color.red : Color.secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }
    // MARK: - Article Image

    private var articleImage: some View {

        Group {
            if let url = article.urlToImage {
                AsyncImage(url: url) { phase in

                    switch phase {

                    case .empty:
                        ProgressView()

                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()

                    case .failure:
                        placeholder

                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: 86, height: 86)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityHidden(true)
    }

    // MARK: - Placeholder

    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.15))
            .overlay {
                Image(systemName: "photo")
                    .foregroundStyle(.secondary)
            }
    }
}
