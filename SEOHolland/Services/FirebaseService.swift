//
//  FirebaseService.swift
//  SEO Master
//
//  Centralized Firebase service for all data operations
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

@MainActor
class FirebaseService: ObservableObject {
    static let shared = FirebaseService()
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    
    // MARK: - User Operations
    
    func createUser(uid: String, email: String, name: String, businessName: String, businessType: String) async throws {
        let userData: [String: Any] = [
            "email": email,
            "name": name,
            "businessName": businessName,
            "businessType": businessType,
            "isAdmin": false,
            "subscription": "basic",
            "joinedDate": Timestamp(date: Date())
        ]
        
        try await db.collection("users").document(uid).setData(userData)
    }
    
    func fetchUser(uid: String) async throws -> User {
        let snapshot = try await db.collection("users").document(uid).getDocument()
        
        guard snapshot.exists, let data = snapshot.data() else {
            throw NSError(domain: "FirebaseService", code: 404, userInfo: [NSLocalizedDescriptionKey: "User not found"])
        }
        
        return User(
            id: uid,
            email: data["email"] as? String ?? "",
            name: data["name"] as? String ?? "",
            businessName: data["businessName"] as? String ?? "",
            businessType: data["businessType"] as? String ?? "",
            isAdmin: data["isAdmin"] as? Bool ?? false,
            subscription: data["subscription"] as? String ?? "basic",
            joinedDate: (data["joinedDate"] as? Timestamp)?.dateValue() ?? Date()
        )
    }
    
    func updateUserProfile(uid: String, name: String, businessName: String, businessType: String) async throws {
        let updates: [String: Any] = [
            "name": name,
            "businessName": businessName,
            "businessType": businessType
        ]
        
        try await db.collection("users").document(uid).updateData(updates)
    }
    
    // MARK: - Dashboard Data
    
    func fetchDashboardStats(userId: String) async throws -> DashboardStats {
        // In production, fetch from Firestore
        // For now, return mock data
        return DashboardStats(
            totalRankings: 45,
            rankingChange: 12.5,
            totalVisitors: 2847,
            visitorChange: 8.3,
            totalReviews: 156,
            reviewChange: 15.2,
            totalCitations: 89,
            citationChange: 5.7
        )
    }
    
    func fetchRankingData(userId: String, days: Int) async throws -> [RankingDataPoint] {
        let calendar = Calendar.current
        let today = Date()
        
        return (0..<days).compactMap { dayOffset in
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else {
                return nil
            }
            
            // Simulate improving rankings (lower position = better)
            let position = Double(50 - dayOffset + Int.random(in: -5...5))
            return RankingDataPoint(date: date, position: max(1, position))
        }.reversed()
    }
    
    func fetchRecentActivities(userId: String) async throws -> [Activity] {
        // In production, fetch from Firestore
        return [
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
    
    // MARK: - Keywords
    
    func fetchKeywords(userId: String) async throws -> [KeywordRanking] {
        // In production, fetch from Firestore
        return [
            KeywordRanking(keyword: "italian restaurant", currentPosition: 3, previousPosition: 5, searchVolume: 1200, difficulty: "Medium"),
            KeywordRanking(keyword: "best pasta near me", currentPosition: 7, previousPosition: 12, searchVolume: 890, difficulty: "High"),
            KeywordRanking(keyword: "pizza delivery", currentPosition: 15, previousPosition: 15, searchVolume: 2100, difficulty: "High"),
            KeywordRanking(keyword: "authentic italian food", currentPosition: 8, previousPosition: 10, searchVolume: 450, difficulty: "Low"),
            KeywordRanking(keyword: "italian food near me", currentPosition: 4, previousPosition: 6, searchVolume: 1500, difficulty: "High"),
            KeywordRanking(keyword: "fine dining", currentPosition: 12, previousPosition: 18, searchVolume: 800, difficulty: "Medium")
        ]
    }
    
    func addKeyword(userId: String, keyword: String) async throws {
        let keywordData: [String: Any] = [
            "keyword": keyword,
            "userId": userId,
            "currentPosition": 100, // Initial position
            "previousPosition": 100,
            "searchVolume": 0,
            "difficulty": "Unknown",
            "createdAt": Timestamp(date: Date())
        ]
        
        try await db.collection("keywords").addDocument(data: keywordData)
    }
    
    // MARK: - Reports
    
    func fetchReports(userId: String) async throws -> [SEOReport] {
        // In production, fetch from Firestore
        return [
            SEOReport(
                title: "October 2024 Performance",
                date: Date().addingTimeInterval(-7 * 24 * 60 * 60),
                type: .monthly,
                summary: "Your rankings improved by 15% with 3 new top-10 keywords.",
                pdfUrl: nil
            ),
            SEOReport(
                title: "Website SEO Audit",
                date: Date().addingTimeInterval(-14 * 24 * 60 * 60),
                type: .audit,
                summary: "Comprehensive analysis of your website's SEO health and optimization opportunities.",
                pdfUrl: nil
            ),
            SEOReport(
                title: "Competitor Analysis",
                date: Date().addingTimeInterval(-21 * 24 * 60 * 60),
                type: .competitor,
                summary: "Detailed comparison with top 5 competitors in your area.",
                pdfUrl: nil
            )
        ]
    }
    
    func requestReport(userId: String, reportType: SEOReport.ReportType) async throws {
        let reportRequest: [String: Any] = [
            "userId": userId,
            "reportType": reportType.rawValue,
            "requestedAt": Timestamp(date: Date()),
            "status": "pending"
        ]
        
        try await db.collection("reportRequests").addDocument(data: reportRequest)
    }
    
    // MARK: - Admin Operations
    
    func fetchAllClients() async throws -> [User] {
        let snapshot = try await db.collection("users")
            .whereField("isAdmin", isEqualTo: false)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc -> User? in
            let data = doc.data()
            return User(
                id: doc.documentID,
                email: data["email"] as? String ?? "",
                name: data["name"] as? String ?? "",
                businessName: data["businessName"] as? String ?? "",
                businessType: data["businessType"] as? String ?? "",
                isAdmin: data["isAdmin"] as? Bool ?? false,
                subscription: data["subscription"] as? String ?? "basic",
                joinedDate: (data["joinedDate"] as? Timestamp)?.dateValue() ?? Date()
            )
        }
    }
    
    func fetchAdminStats() async throws -> AdminStats {
        let usersSnapshot = try await db.collection("users")
            .whereField("isAdmin", isEqualTo: false)
            .getDocuments()
        
        return AdminStats(
            totalClients: usersSnapshot.documents.count,
            activeProjects: 8, // Mock data
            monthlyRevenue: 2988,
            pendingTasks: 5
        )
    }
}

// MARK: - Supporting Models

struct DashboardStats {
    let totalRankings: Int
    let rankingChange: Double
    let totalVisitors: Int
    let visitorChange: Double
    let totalReviews: Int
    let reviewChange: Double
    let totalCitations: Int
    let citationChange: Double
}

struct AdminStats {
    let totalClients: Int
    let activeProjects: Int
    let monthlyRevenue: Int
    let pendingTasks: Int
}
