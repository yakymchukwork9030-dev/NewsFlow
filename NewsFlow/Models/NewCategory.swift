//
//  NewCategory.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 02.12.2026.
//

import Foundation

enum NewsCategory: String, CaseIterable, Identifiable {

    case general
    case business
    case sports
    case health
    case technology
    case science
    case entertainment

    var id: String {
        rawValue
    }
}
