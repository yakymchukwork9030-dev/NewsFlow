//
//  ContentView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 01.12.2026.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView(newsService: NewsService())
                .tabItem {
                    Label("News", systemImage: "newspaper")
                }
            
            CategoriesView(newsService: NewsService())
                .tabItem {
                    Label("Categories", systemImage: "square.grid.2x2")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(
            for: FavoriteArticle.self,
            inMemory: true
        )
}
