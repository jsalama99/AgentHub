//
//  ProfileView.swift
//  AgentHub
//
//  User profile and settings
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var dataManager: DataManager
    @State private var showingSettings = false
    @State private var showingSubscription = false
    
    var body: some View {
        NavigationView {
            List {
                // Profile Header
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.purple]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Text(String((authManager.currentUser?.name.prefix(1) ?? "U").uppercased()))
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authManager.currentUser?.name ?? "User")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text(authManager.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(authManager.currentUser?.userType.rawValue.capitalized ?? "")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Subscription
                Section {
                    let subscription = subscriptionManager.getSubscription(for: authManager.currentUser?.id ?? UUID())
                    
                    NavigationLink(destination: SubscriptionView()) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Subscription")
                                    .font(.headline)
                                Text(subscription.tier.rawValue.capitalized + " Plan")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if subscription.tier == .free {
                                Text("Upgrade")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
                
                // Current Role
                Section("Current Role") {
                    HStack {
                        Image(systemName: authManager.selectedRole == .hiring ? "briefcase.fill" : "hammer.fill")
                            .foregroundColor(.blue)
                        Text(authManager.selectedRole == .hiring ? "Hiring" : "AI Developer")
                            .font(.headline)
                        Spacer()
                    }
                    
                    Button(action: {
                        authManager.switchRole()
                    }) {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("Switch to \(authManager.selectedRole == .hiring ? "Developer" : "Hiring") Mode")
                        }
                    }
                }
                
                // Options
                Section("Account") {
                    if authManager.currentUser?.userType == .developer || authManager.currentUser?.userType == .both {
                        NavigationLink(destination: AgentProfileEditView()) {
                            Label("Edit Agent Profile", systemImage: "person.circle")
                        }
                    }
                    
                    NavigationLink(destination: SettingsView()) {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
                
                // Sign Out
                Section {
                    Button(action: {
                        authManager.signOut()
                    }) {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        List {
            Section("Preferences") {
                Toggle("Notifications", isOn: .constant(true))
                Toggle("Email Updates", isOn: .constant(true))
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                Link("Terms of Service", destination: URL(string: "https://example.com/terms")!)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AgentProfileEditView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    
    @State private var displayName = ""
    @State private var bio = ""
    @State private var hourlyRate = ""
    @State private var location = ""
    @State private var selectedSkills: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    let allSkills = ["Python", "JavaScript", "TensorFlow", "PyTorch", "OpenAI API", "NLP", "Computer Vision", "React", "Node.js", "LangChain", "Automation", "RPA"]
    
    var body: some View {
        Form {
            Section("Profile") {
                TextField("Display Name", text: $displayName)
                TextField("Bio", text: $bio, axis: .vertical)
                    .lineLimit(5...10)
                TextField("Location", text: $location)
            }
            
            Section("Pricing") {
                TextField("Hourly Rate ($)", text: $hourlyRate)
                    .keyboardType(.decimalPad)
            }
            
            Section("Skills") {
                NavigationLink("Select Skills") {
                    SkillSelectionView(selectedSkills: $selectedSkills, allSkills: allSkills)
                }
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    Task {
                        await saveProfile()
                    }
                }
                .disabled(isLoading)
            }
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            if let error = errorMessage {
                Text(error)
            }
        }
    }
    
    private func saveProfile() async {
        isLoading = true
        errorMessage = nil
        
        defer {
            Task { @MainActor in
                isLoading = false
            }
        }
        
        let agent = Agent(
            userId: authManager.currentUser?.id ?? UUID(),
            displayName: displayName.isEmpty ? authManager.currentUser?.name ?? "Agent" : displayName,
            bio: bio,
            skills: selectedSkills,
            hourlyRate: Double(hourlyRate),
            location: location.isEmpty ? nil : location
        )
        
        do {
            try await dataManager.addAgent(agent)
            await MainActor.run {
                dismiss()
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
}

