//
//  ClientDashboardView.swift
//  SEO Master
//
//  Professional client dashboard with beautiful cards and animations
//

import SwiftUI
import Charts

struct ClientTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
            
            ReportsView()
                .tabItem {
                    Label("Reports", systemImage: "doc.text.fill")
                }
            
            KeywordsView()
                .tabItem {
                    Label("Keywords", systemImage: "key.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color("AppPrimaryColor"))
    }
}

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var selectedPeriod = "7d"
    let periods = ["7d", "30d", "90d"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome Header
                    welcomeHeader
                    
                    // Period Selector
                    periodSelector
                    
                    // Stats Cards
                    statsGrid
                    
                    // Ranking Chart
                    rankingChart
                    
                    // Recent Activity
                    recentActivity
                    
                    // Quick Actions
                    quickActions
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.refreshData()
            }
        }
        .onAppear {
            viewModel.loadData()
        }
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color("AppPrimaryColor"), Color("AppSecondaryColor")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                
                Text(viewModel.clientName)
                    .font(.system(size: 22, weight: .bold))
                
                Text(viewModel.businessName)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Notification Bell
            Button(action: {}) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color("AppPrimaryColor"))
                    
                    if viewModel.hasNotifications {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 10, height: 10)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Period Selector
    private var periodSelector: some View {
        HStack(spacing: 12) {
            ForEach(periods, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring()) {
                        selectedPeriod = period
                        viewModel.changePeriod(period)
                    }
                }) {
                    Text(periodLabel(period))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedPeriod == period ? .white : Color("AppPrimaryColor"))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            selectedPeriod == period ?
                            AnyView(LinearGradient(
                                colors: [Color("AppPrimaryColor"), Color("AppSecondaryColor")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )) :
                            AnyView(Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color("AppPrimaryColor"), lineWidth: selectedPeriod == period ? 0 : 1.5)
                        )
                        .cornerRadius(20)
                }
            }
        }
    }
    
    // MARK: - Stats Grid
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                title: "Rankings",
                value: "\(viewModel.totalRankings)",
                change: viewModel.rankingChange,
                icon: "chart.line.uptrend.xyaxis",
                color: Color.blue
            )
            
            StatCard(
                title: "Visitors",
                value: "\(viewModel.totalVisitors)",
                change: viewModel.visitorChange,
                icon: "person.3.fill",
                color: Color.green
            )
            
            StatCard(
                title: "Reviews",
                value: "\(viewModel.totalReviews)",
                change: viewModel.reviewChange,
                icon: "star.fill",
                color: Color.orange
            )
            
            StatCard(
                title: "Citations",
                value: "\(viewModel.totalCitations)",
                change: viewModel.citationChange,
                icon: "link.circle.fill",
                color: Color.purple
            )
        }
    }
    
    // MARK: - Ranking Chart
    private var rankingChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ranking Progress")
                        .font(.system(size: 18, weight: .bold))
                    
                    Text("Average position over time")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "arrow.up.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.green)
            }
            
            // Chart
            if #available(iOS 16.0, *) {
                Chart(viewModel.rankingData) { data in
                    LineMark(
                        x: .value("Date", data.date),
                        y: .value("Position", data.position)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryColor"), Color("AppSecondaryColor")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    
                    AreaMark(
                        x: .value("Date", data.date),
                        y: .value("Position", data.position)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryColor").opacity(0.3), Color("AppSecondaryColor").opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .frame(height: 200)
                .chartYScale(domain: .automatic(includesZero: false, reversed: true))
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month().day())
                    }
                }
            } else {
                // Fallback for iOS 15
                Text("Chart requires iOS 16+")
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Recent Activity
    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.system(size: 18, weight: .bold))
            
            ForEach(viewModel.recentActivities) { activity in
                HStack(spacing: 16) {
                    Circle()
                        .fill(activity.color.opacity(0.2))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: activity.icon)
                                .foregroundColor(activity.color)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(activity.title)
                            .font(.system(size: 15, weight: .semibold))
                        
                        Text(activity.description)
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(activity.time)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Quick Actions
    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.system(size: 18, weight: .bold))
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionButton(
                    title: "View Report",
                    icon: "doc.text.fill",
                    color: .blue
                ) {
                    // Action
                }
                
                QuickActionButton(
                    title: "Keywords",
                    icon: "key.fill",
                    color: .green
                ) {
                    // Action
                }
                
                QuickActionButton(
                    title: "Support",
                    icon: "message.fill",
                    color: .orange
                ) {
                    // Action
                }
                
                QuickActionButton(
                    title: "Settings",
                    icon: "gearshape.fill",
                    color: .purple
                ) {
                    // Action
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private func periodLabel(_ period: String) -> String {
        switch period {
        case "7d": return "7 Days"
        case "30d": return "30 Days"
        case "90d": return "90 Days"
        default: return period
        }
    }
}

// MARK: - Stat Card Component
struct StatCard: View {
    let title: String
    let value: String
    let change: Double
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                        .font(.system(size: 12, weight: .bold))
                    
                    Text(String(format: "%.1f%%", abs(change)))
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(change >= 0 ? .green : .red)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background((change >= 0 ? Color.green : Color.red).opacity(0.1))
                .cornerRadius(8)
            }
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 22))
                            .foregroundColor(color)
                    )
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
        }
    }
}

// MARK: - Preview
struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
    }
}
