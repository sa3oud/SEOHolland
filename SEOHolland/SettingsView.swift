//
//  SettingsView.swift
//  SEO Master
//
//  Settings screen with user profile and sign out
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSignOutAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // User Profile Section
                Section {
                    HStack(spacing: 16) {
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
                                Text(authViewModel.currentUser?.name.prefix(1).uppercased() ?? "U")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.currentUser?.name ?? "User")
                                .font(.headline)
                            
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 12))
                                Text(authViewModel.currentUser?.subscription.capitalized ?? "Basic")
                                    .font(.caption)
                            }
                            .foregroundColor(.orange)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Business Info Section
                Section("Business Information") {
                    HStack {
                        Image(systemName: "building.2")
                            .foregroundColor(Color("AppPrimaryColor"))
                            .frame(width: 30)
                        Text(authViewModel.currentUser?.businessName ?? "N/A")
                    }
                    
                    HStack {
                        Image(systemName: "tag")
                            .foregroundColor(Color("AppPrimaryColor"))
                            .frame(width: 30)
                        Text(authViewModel.currentUser?.businessType.capitalized ?? "N/A")
                    }
                }
                
                // Account Settings
                Section("Account") {
                    NavigationLink(destination: Text("Edit Profile")) {
                        Label("Edit Profile", systemImage: "person.circle")
                    }
                    
                    NavigationLink(destination: Text("Change Password")) {
                        Label("Change Password", systemImage: "lock.rotation")
                    }
                    
                    NavigationLink(destination: Text("Subscription")) {
                        Label("Subscription", systemImage: "crown")
                    }
                }
                
                // App Settings
                Section("App Settings") {
                    NavigationLink(destination: Text("Notifications")) {
                        Label("Notifications", systemImage: "bell")
                    }
                    
                    NavigationLink(destination: Text("Privacy")) {
                        Label("Privacy", systemImage: "hand.raised")
                    }
                }
                
                // Support
                Section("Support") {
                    NavigationLink(destination: Text("Help Center")) {
                        Label("Help Center", systemImage: "questionmark.circle")
                    }
                    
                    NavigationLink(destination: Text("Contact Us")) {
                        Label("Contact Us", systemImage: "envelope")
                    }
                    
                    Link(destination: URL(string: "https://seomaster.com")!) {
                        Label("Visit Website", systemImage: "globe")
                    }
                }
                
                // Sign Out Section
                Section {
                    Button(action: {
                        showSignOutAlert = true
                    }) {
                        HStack {
                            Spacer()
                            Label("Sign Out", systemImage: "arrow.right.square")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
                
                // App Info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(AuthViewModel())
    }
}
