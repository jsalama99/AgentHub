//
//  ContentView.swift
//  AgentHub
//
//  Main entry point and navigation
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                if authManager.hasSelectedRole {
                    MainTabView()
                } else {
                    RoleSelectionView()
                }
            } else {
                AuthenticationView()
            }
        }
    }
}

struct RoleSelectionView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Welcome to AgentHub")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("How would you like to use the app?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Role Options
            VStack(spacing: 16) {
                // Hiring Option
                Button(action: { authManager.selectRole(.hiring) }) {
                    HStack(spacing: 16) {
                        Image(systemName: "briefcase.fill")
                            .font(.title)
                            .frame(width: 50)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I'm Hiring")
                                .font(.headline)
                            Text("Find AI agent developers for your projects")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Developer Option
                Button(action: { authManager.selectRole(.developer) }) {
                    HStack(spacing: 16) {
                        Image(systemName: "hammer.fill")
                            .font(.title)
                            .frame(width: 50)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I'm an AI Agent Developer")
                                .font(.headline)
                            Text("Browse projects and find work")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal)
            
            Spacer()
            
            Text("You can switch roles anytime from your profile")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom)
        }
    }
}
