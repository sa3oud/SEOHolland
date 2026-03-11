//
//  KeywordRanking.swift
//  SEO Master
//
//  Keyword ranking data model
//

import Foundation
import SwiftUI

struct KeywordRanking: Identifiable {
    let id = UUID()
    let keyword: String
    let currentPosition: Int
    let previousPosition: Int
    let searchVolume: Int
    let difficulty: String
    
    var change: Int {
        previousPosition - currentPosition // Positive = improvement
    }
    
    var changeIcon: String {
        if change > 0 {
            return "arrow.up"
        } else if change < 0 {
            return "arrow.down"
        } else {
            return "minus"
        }
    }
    
    var changeColor: Color {
        if change > 0 {
            return .green
        } else if change < 0 {
            return .red
        } else {
            return .gray
        }
    }
}
