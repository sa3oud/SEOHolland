//
//  RankingDataPoint.swift
//  SEO Master
//
//  Ranking chart data point model
//

import Foundation

struct RankingDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let position: Double
}
