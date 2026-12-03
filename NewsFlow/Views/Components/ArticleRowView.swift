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

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            articleImage

            VStack(alignment: .leading, spacing: 6) {

                Text(article.title)
                    .font(.headline)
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

                Text(article.publishedAt, format: .dateTime
                    .day()
                    .month(.abbreviated)
                    .year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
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
        .frame(width: 100, height: 100)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
