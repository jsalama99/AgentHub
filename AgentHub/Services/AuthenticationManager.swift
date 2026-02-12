//
//  AuthenticationManager.swift
//  AgentHub
//
//  Handles user authentication and session management
//

import Foundation
import SwiftUI
import Combine

// The role the user is currently operating as
enum UserRole: String, Codable {
    case hiring = "hiring"      // Client looking to hire
    case developer = "developer" // AI agent developer looking for work
}

class AuthenticationManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var selectedRole: UserRole?
    
    // In a real app, this would connect to a backend service
    // For now, using UserDefaults for persistence
    private let userDefaults = UserDefaults.standard
    private let userKey = "currentUser"
    private let roleKey = "selectedRole"
    
    init() {
        loadUser()
        loadRole()
    }
    
    var hasSelectedRole: Bool {
        selectedRole != nil
    }
    
    func selectRole(_ role: UserRole) {
        selectedRole = role
        userDefaults.set(role.rawValue, forKey: roleKey)
    }
    
    private func loadRole() {
        if let roleString = userDefaults.string(forKey: roleKey),
           let role = UserRole(rawValue: roleString) {
            selectedRole = role
        }
    }
    
    func switchRole() {
        if selectedRole == .hiring {
            selectRole(.developer)
        } else {
            selectRole(.hiring)
        }
    }
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate API call
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // In production, validate with backend
        let user = User(
            email: email,
            name: email.components(separatedBy: "@").first?.capitalized ?? "User",
            userType: .both
        )
        
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            saveUser(user)
        }
    }
    
    func signUp(email: String, password: String, name: String, userType: UserType) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate API call
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        let user = User(
            email: email,
            name: name,
            userType: userType
        )
        
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            saveUser(user)
        }
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        selectedRole = nil
        userDefaults.removeObject(forKey: userKey)
        userDefaults.removeObject(forKey: roleKey)
    }
    
    private func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: userKey)
        }
    }
    
    private func loadUser() {
        if let data = userDefaults.data(forKey: userKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            self.currentUser = user
            self.isAuthenticated = true
        }
    }
}

