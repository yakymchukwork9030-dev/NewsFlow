//
//  ViewState.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation

enum ViewState: Equatable {
    case idle
    case loading
    case content
    case empty
    case error(String)
}
