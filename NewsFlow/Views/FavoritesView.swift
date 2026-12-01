//
//  FavoritesView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import SwiftUI

struct FavoritesView: View {
    var body: some View {
        NavigationStack {
            Text("Laters news")
                .navigationTitle("Favorites News")
        }
    }
}

#Preview {
    FavoritesView()
}
