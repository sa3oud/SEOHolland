//
//  AuthViewModel.swift
//  SEO Master
//
//  Handles authentication logic with Firebase
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    init() {
        print("🟣 AuthViewModel initialized")
        checkAuthStatus()
    }
    
    func checkAuthStatus() {
        print("🔍 Checking auth status...")
        if let firebaseUser = auth.currentUser {
            print("✅ Found existing Firebase user:", firebaseUser.email ?? "no email")
            print("   UID:", firebaseUser.uid)
            loadUserData(uid: firebaseUser.uid)
        } else {
            print("ℹ️ No existing Firebase user found")
            isAuthenticated = false
        }
    }
    
    func signIn(email: String, password: String) async throws {
        print("🟢 ==================")
        print("🟢 AuthViewModel.signIn called")
        print("   Email:", email)
        print("   Password length:", password.count)
        print("🟢 ==================")
        
        isLoading = true
        defer {
            isLoading = false
            print("🟢 AuthViewModel.signIn finished, isLoading =", isLoading)
        }
        
        do {
            print("🔥 Calling Firebase auth.signIn...")
            let result = try await auth.signIn(withEmail: email, password: password)
            print("✅ Firebase signIn successful!")
            print("   User ID:", result.user.uid)
            print("   Email:", result.user.email ?? "no email")
            print("   Email verified:", result.user.isEmailVerified)
            
            print("🔥 Now loading user data from Firestore...")
            loadUserData(uid: result.user.uid)
        } catch {
            print("❌ Firebase signIn failed!")
            print("   Error type:", type(of: error))
            print("   Error description:", error.localizedDescription)
            print("   Full error:", error)
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func signUp(email: String, password: String, name: String, businessName: String, businessType: String) async throws {
        print("🟣 ==================")
        print("🟣 AuthViewModel.signUp called")
        print("   Email:", email)
        print("   Name:", name)
        print("   Business:", businessName)
        print("🟣 ==================")
        
        isLoading = true
        defer {
            isLoading = false
            print("🟣 signUp finished")
        }
        
        do {
            print("🔥 Creating Firebase Auth user...")
            let result = try await auth.createUser(withEmail: email, password: password)
            print("✅ Firebase user created! UID:", result.user.uid)
            
            print("🔥 Creating Firestore user document...")
            let userData: [String: Any] = [
                "email": email,
                "name": name,
                "businessName": businessName,
                "businessType": businessType,
                "isAdmin": false,
                "subscription": "basic",
                "joinedDate": FirebaseFirestore.Timestamp(date: Date())
            ]
            
            try await db.collection("users").document(result.user.uid).setData(userData)
            print("✅ Firestore user document created!")
            
            print("🔥 Loading user data...")
            loadUserData(uid: result.user.uid)
        } catch {
            print("❌ SignUp error:", error.localizedDescription)
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func signOut() {
        print("🔴 Signing out...")
        do {
            try auth.signOut()
            isAuthenticated = false
            currentUser = nil
            print("✅ Sign out successful")
        } catch {
            print("❌ Sign out error:", error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }
    
    func resetPassword(email: String) async throws {
        print("🔵 Sending password reset email to:", email)
        do {
            try await auth.sendPasswordReset(withEmail: email)
            print("✅ Password reset email sent")
        } catch {
            print("❌ Password reset error:", error.localizedDescription)
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    private func loadUserData(uid: String) {
        print("🟡 ==================")
        print("🟡 loadUserData called")
        print("   UID:", uid)
        print("🟡 ==================")
        
        db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else {
                print("❌ self is nil in loadUserData")
                return
            }
            
            if let error = error {
                print("❌ Error loading user data from Firestore:")
                print("   Error:", error.localizedDescription)
                self.errorMessage = error.localizedDescription
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                print("❌ User document does not exist in Firestore!")
                print("   UID:", uid)
                print("   Collection: users")
                self.errorMessage = "User data not found. Please contact support."
                return
            }
            
            guard let data = snapshot.data() else {
                print("❌ Could not extract data from snapshot")
                self.errorMessage = "User data not found"
                return
            }
            
            print("✅ User data loaded from Firestore:")
            print("   Email:", data["email"] as? String ?? "nil")
            print("   Name:", data["name"] as? String ?? "nil")
            print("   Business:", data["businessName"] as? String ?? "nil")
            print("   isAdmin:", data["isAdmin"] as? Bool ?? false)
            
            self.currentUser = User(
                id: uid,
                email: data["email"] as? String ?? "",
                name: data["name"] as? String ?? "",
                businessName: data["businessName"] as? String ?? "",
                businessType: data["businessType"] as? String ?? "",
                isAdmin: data["isAdmin"] as? Bool ?? false,
                subscription: data["subscription"] as? String ?? "basic",
                joinedDate: (data["joinedDate"] as? FirebaseFirestore.Timestamp)?.dateValue() ?? Date()
            )
            
            print("✅ currentUser object created:")
            print("   ID:", self.currentUser?.id ?? "nil")
            print("   Email:", self.currentUser?.email ?? "nil")
            print("   isAdmin:", self.currentUser?.isAdmin ?? false)
            
            print("🔓 Setting isAuthenticated = true")
            self.isAuthenticated = true
            print("✅ isAuthenticated is now:", self.isAuthenticated)
            print("🟡 loadUserData complete!")
        }
    }
}
