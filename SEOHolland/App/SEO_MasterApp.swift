//
//  SEO_MasterApp.swift
//  SEO Master - Professional SEO Service Platform
//
//  Created by Your Name
//  Copyright © 2025. All rights reserved.
//

import SwiftUI
import Firebase

@main
struct SEO_MasterApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    init() {
        print("🚀 App Initializing...")
        FirebaseApp.configure()
        print("🔥 Firebase configured")
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authViewModel)
                .onAppear {
                    print("🟢 RootView appeared")
                    print("🔐 isAuthenticated:", authViewModel.isAuthenticated)
                }
        }
    }
    
    private func configureAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(named: "AppPrimaryColor")
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
}

// MARK: - Root View
struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                if authViewModel.currentUser?.isAdmin == true {
                    AdminTabView()
                } else {
                    ClientTabView()
                }
            } else {
                LoginView()
            }
        }
        .onAppear {
            print("🔄 Checking auth status...")
            authViewModel.checkAuthStatus()
        }
    }
}

// MARK: - Admin Tab View
struct AdminTabView: View {
    var body: some View {
        TabView {
            AdminDashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
            
            ClientsView()
                .tabItem {
                    Label("Clients", systemImage: "person.3.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color("AppPrimaryColor"))
    }
}

// MARK: - Admin Dashboard
struct AdminDashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Admin Dashboard")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Welcome, Admin!")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        AdminStatCard(title: "Total Clients", value: "12", icon: "person.3.fill", color: .blue)
                        AdminStatCard(title: "Active Projects", value: "8", icon: "folder.fill", color: .green)
                        AdminStatCard(title: "This Month", value: "€2,988", icon: "eurosign.circle.fill", color: .orange)
                        AdminStatCard(title: "Pending Tasks", value: "5", icon: "checkmark.circle.fill", color: .purple)
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Admin")
        }
    }
}

struct AdminStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

struct ClientsView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Active Clients") {
                    ForEach(1...5, id: \.self) { index in
                        HStack {
                            Circle()
                                .fill(Color.blue.opacity(0.2))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text("C\(index)")
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Client \(index)")
                                    .font(.headline)
                                Text("Restaurant")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Clients")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}
