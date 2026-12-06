//
//  NewsFlowApp.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 01.12.2026.
//

import SwiftUI
import SwiftData

@main
struct NewsFlowApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: FavoriteArticle.self)
    }
}
