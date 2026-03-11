//
//  SignUpView.swift
//  SEO Master
//
//  Allow clients to create their own accounts
//

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var name = ""
    @State private var businessName = ""
    @State private var businessType = "restaurant" // Default
    
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    let businessTypes = ["restaurant", "photographer", "taxi", "other"]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [Color("AppPrimaryColor"), Color("AppSecondaryColor")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                            
                            Text("Create Account")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Join SEO Master today")
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.top, 40)
                        .padding(.bottom, 20)
                        
                        // Form Card
                        VStack(spacing: 20) {
                            // Personal Info
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Personal Information")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                FormField(
                                    icon: "person",
                                    placeholder: "Full Name",
                                    text: $name
                                )
                                
                                FormField(
                                    icon: "envelope",
                                    placeholder: "Email",
                                    text: $email,
                                    keyboardType: .emailAddress
                                )
                            }
                            
                            Divider()
                            
                            // Business Info
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Business Information")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                FormField(
                                    icon: "building.2",
                                    placeholder: "Business Name",
                                    text: $businessName
                                )
                                
                                // Business Type Picker
                                VStack(alignment: .leading, spacing: 8) {
                                    Label("Business Type", systemImage: "tag")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.gray)
                                    
                                    Menu {
                                        ForEach(businessTypes, id: \.self) { type in
                                            Button(action: {
                                                businessType = type
                                            }) {
                                                Text(type.capitalized)
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Image(systemName: "tag")
                                                .foregroundColor(.gray)
                                            Text(businessType.capitalized)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                                .foregroundColor(.gray)
                                        }
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(12)
                                    }
                                }
                            }
                            
                            Divider()
                            
                            // Password
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Security")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                FormField(
                                    icon: "lock",
                                    placeholder: "Password (min 6 characters)",
                                    text: $password,
                                    isSecure: true
                                )
                                
                                FormField(
                                    icon: "lock.fill",
                                    placeholder: "Confirm Password",
                                    text: $confirmPassword,
                                    isSecure: true
                                )
                            }
                            
                            // Sign Up Button
                            Button(action: {
                                hideKeyboard()
                                signUp()
                            }) {
                                HStack {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Create Account")
                                            .font(.system(size: 18, weight: .bold))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    LinearGradient(
                                        colors: isFormValid ? [Color("AppPrimaryColor"), Color("AppSecondaryColor")] : [Color.gray, Color.gray],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .shadow(color: Color("AppPrimaryColor").opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                            .disabled(!isFormValid || isLoading)
                            
                            // Terms
                            Text("By creating an account, you agree to our Terms of Service and Privacy Policy")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            // Back to Login
                            Button(action: {
                                dismiss()
                            }) {
                                HStack(spacing: 4) {
                                    Text("Already have an account?")
                                        .foregroundColor(.secondary)
                                    Text("Sign In")
                                        .foregroundColor(Color("AppPrimaryColor"))
                                        .fontWeight(.semibold)
                                }
                                .font(.system(size: 14))
                            }
                        }
                        .padding(24)
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 20)
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundColor(.white)
                    }
                }
            }
            .alert("Sign Up Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Validation
    private var isFormValid: Bool {
        !email.isEmpty &&
        !password.isEmpty &&
        !name.isEmpty &&
        !businessName.isEmpty &&
        password.count >= 6 &&
        password == confirmPassword &&
        email.contains("@")
    }
    
    // MARK: - Sign Up Function
    private func signUp() {
        guard isFormValid else { return }
        
        isLoading = true
        
        Task {
            do {
                try await authViewModel.signUp(
                    email: email,
                    password: password,
                    name: name,
                    businessName: businessName,
                    businessType: businessType
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }
    
    // MARK: - Hide Keyboard
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Form Field Component
struct FormField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .autocapitalization(keyboardType == .emailAddress ? .none : .words)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Preview
struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        SignUpView()
            .environmentObject(AuthViewModel())
    }
}
