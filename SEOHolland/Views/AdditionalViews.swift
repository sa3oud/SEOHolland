//
//  AdditionalViews.swift
//  SEO Master
//
//  Contains KeywordsView and ReportsView
//

import SwiftUI

// MARK: - Keywords View
struct KeywordsView: View {
    @StateObject private var viewModel = KeywordsViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                // Search bar
                SearchBar(text: $searchText)
                
                // Top Keywords Section
                Section {
                    ForEach(viewModel.filteredKeywords(searchText: searchText)) { keyword in
                        KeywordRow(keyword: keyword)
                    }
                } header: {
                    HStack {
                        Text("Your Keywords")
                        Spacer()
                        Text("\(viewModel.keywords.count) total")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Keywords")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Add keyword action
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color("AppPrimaryColor"))
                    }
                }
            }
            .refreshable {
                await viewModel.refreshKeywords()
            }
        }
    }
}

struct KeywordRow: View {
    let keyword: KeywordRanking
    
    var body: some View {
        HStack(spacing: 16) {
            // Position badge
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(positionColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Text("#\(keyword.currentPosition)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(positionColor)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(keyword.keyword)
                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 12) {
                    Label("\(keyword.searchVolume)", systemImage: "magnifyingglass")
                    Label(keyword.difficulty, systemImage: "chart.bar.fill")
                }
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Change indicator
            HStack(spacing: 4) {
                Image(systemName: keyword.changeIcon)
                Text("\(abs(keyword.change))")
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(keyword.changeColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(keyword.changeColor.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(.vertical, 8)
    }
    
    private var positionColor: Color {
        if keyword.currentPosition <= 3 {
            return .green
        } else if keyword.currentPosition <= 10 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Reports View
struct ReportsView: View {
    @StateObject private var viewModel = ReportsViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.reports) { report in
                        ReportCard(report: report)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Reports")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Request new report
                    }) {
                        Image(systemName: "doc.badge.plus")
                            .foregroundColor(Color("AppPrimaryColor"))
                    }
                }
            }
            .refreshable {
                await viewModel.refreshReports()
            }
        }
    }
}

struct ReportCard: View {
    let report: SEOReport
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                // Report type icon
                Circle()
                    .fill(reportColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: reportIcon)
                            .font(.system(size: 22))
                            .foregroundColor(reportColor)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(report.type.rawValue)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(reportColor)
                    
                    Text(report.title)
                        .font(.system(size: 18, weight: .bold))
                    
                    Text(report.formattedDate)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Text(report.summary)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Button(action: {
                    // View report
                }) {
                    Label("View Report", systemImage: "doc.text")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("AppPrimaryColor"))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Button(action: {
                    // Download PDF
                }) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(Color("AppPrimaryColor"))
                        .padding(8)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private var reportColor: Color {
        switch report.type {
        case .monthly: return .blue
        case .audit: return .orange
        case .competitor: return .purple
        case .custom: return .green
        }
    }
    
    private var reportIcon: String {
        switch report.type {
        case .monthly: return "calendar"
        case .audit: return "list.clipboard"
        case .competitor: return "chart.bar.xaxis"
        case .custom: return "doc.text"
        }
    }
}

// MARK: - Helper Views
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search keywords...", text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .listRowInsets(EdgeInsets())
        .padding(.horizontal)
    }
}

// Placeholder views for navigation
struct NotificationSettingsView: View {
    var body: some View {
        Text("Notification Settings")
            .navigationTitle("Notifications")
    }
}

struct LanguageSettingsView: View {
    var body: some View {
        Text("Language Settings")
            .navigationTitle("Language")
    }
}

// MARK: - ViewModels
@MainActor
class KeywordsViewModel: ObservableObject {
    @Published var keywords: [KeywordRanking] = []
    
    init() {
        loadKeywords()
    }
    
    func loadKeywords() {
        // Mock data - replace with Firebase
        keywords = [
            KeywordRanking(keyword: "italian restaurant", currentPosition: 3, previousPosition: 5, searchVolume: 1200, difficulty: "Medium"),
            KeywordRanking(keyword: "best pasta near me", currentPosition: 7, previousPosition: 12, searchVolume: 890, difficulty: "High"),
            KeywordRanking(keyword: "pizza delivery", currentPosition: 15, previousPosition: 15, searchVolume: 2100, difficulty: "High"),
            KeywordRanking(keyword: "authentic italian food", currentPosition: 8, previousPosition: 10, searchVolume: 450, difficulty: "Low"),
        ]
    }
    
    func filteredKeywords(searchText: String) -> [KeywordRanking] {
        if searchText.isEmpty {
            return keywords
        }
        return keywords.filter { $0.keyword.localizedCaseInsensitiveContains(searchText) }
    }
    
    func refreshKeywords() async {
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        loadKeywords()
    }
}

@MainActor
class ReportsViewModel: ObservableObject {
    @Published var reports: [SEOReport] = []
    
    init() {
        loadReports()
    }
    
    func loadReports() {
        // Mock data - replace with Firebase
        reports = [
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
    
    func refreshReports() async {
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        loadReports()
    }
}
