//
//  DashboardViewModel.swift
//  SEO Master
//
//  Manages dashboard data and business logic
//

import Foundation
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var clientName = "John"
    @Published var businessName = "La Bella Cucina"
    @Published var hasNotifications = true
    
    // Stats
    @Published var totalRankings = 45
    @Published var rankingChange = 12.5
    @Published var totalVisitors = 2847
    @Published var visitorChange = 8.3
    @Published var totalReviews = 156
    @Published var reviewChange = 15.2
    @Published var totalCitations = 89
    @Published var citationChange = 5.7
    
    // Chart Data
    @Published var rankingData: [RankingDataPoint] = []
    
    // Recent Activities
    @Published var recentActivities: [Activity] = []
    
    init() {
        generateMockData()
    }
    
    func loadData() {
        // In production, load from Firebase/API
        generateMockData()
    }
    
    func refreshData() async {
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        generateMockData()
    }
    
    func changePeriod(_ period: String) {
        // Load data for selected period
        generateMockData()
    }
    
    private func generateMockData() {
        // Generate ranking chart data
        let calendar = Calendar.current
        let today = Date()
        
        rankingData = (0...30).compactMap { dayOffset in
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else {
                return nil
            }
            
            // Simulate improving rankings (lower position = better)
            let position = Double(50 - dayOffset + Int.random(in: -5...5))
            return RankingDataPoint(date: date, position: max(1, position))
        }.reversed()
        
        // Generate recent activities
        recentActivities = [
            Activity(
                id: "1",
                title: "New Review Received",
                description: "5-star review on Google",
                icon: "star.fill",
                color: .orange,
                time: "2h ago"
            ),
            Activity(
                id: "2",
                title: "Ranking Improved",
                description: "\"Italian restaurant\" moved to #3",
                icon: "arrow.up.circle.fill",
                color: .green,
                time: "5h ago"
            ),
            Activity(
                id: "3",
                title: "New Citation Added",
                description: "Listed on Yelp",
                icon: "link.circle.fill",
                color: .blue,
                time: "1d ago"
            ),
            Activity(
                id: "4",
                title: "Website Optimized",
                description: "Meta tags updated",
                icon: "wrench.and.screwdriver.fill",
                color: .purple,
                time: "2d ago"
            )
        ]
    }
}

// ⚠️ NO MODEL STRUCTS HERE - They're now in Models/ folder
// RankingDataPoint → Models/RankingDataPoint.swift
// Activity → Models/Activity.swift
// KeywordRanking → Models/KeywordRanking.swift
// SEOReport → Models/SEOReport.swift
