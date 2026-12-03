//
//  APIConfiguration.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 03.12.2026.
//

import Foundation

enum APIConfiguration {
    
    static var apiKey: String? {
        
        guard let key = Bundle.main.object(forInfoDictionaryKey: "NEWS_API_KEY") as? String else {
            return nil
        }
        
        guard !key.isEmpty,
              !key.hasPrefix("$("),
        key != "YOUR_REAL_API_KEY" else {
            return nil
        }
        return key
    }
}
