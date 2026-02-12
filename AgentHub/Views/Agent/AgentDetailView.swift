//
//  AgentDetailView.swift
//  AgentHub
//
//  Detailed view of an agent profile
//

import SwiftUI

struct AgentDetailView: View {
    let agent: Agent
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showingMessage = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Circle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(String(agent.displayName.prefix(1)))
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.white)
                        )
                    
                    VStack(spacing: 4) {
                        HStack {
                            Text(agent.displayName)
                                .font(.title2)
                                .fontWeight(.bold)
                            if agent.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        if let location = agent.location {
                            Label(location, systemImage: "location.fill")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Stats
                    HStack(spacing: 24) {
                        VStack {
                            Text(String(format: "%.1f", agent.rating))
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("Rating")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        VStack {
                            Text("\(agent.completedProjects)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("Projects")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        VStack {
                            Text("\(agent.experience)+")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("Years")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .frame(maxWidth: .infinity)
                .padding()
                
                // Bio
                VStack(alignment: .leading, spacing: 8) {
                    Text("About")
                        .font(.headline)
                    Text(agent.bio)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Skills
                VStack(alignment: .leading, spacing: 12) {
                    Text("Skills")
                        .font(.headline)
                    FlowLayout(items: agent.skills) { skill in
                        Text(skill)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
                
                // Pricing
                if agent.hourlyRate != nil || agent.projectRate != nil {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Pricing")
                            .font(.headline)
                        VStack(alignment: .leading, spacing: 8) {
                            if let hourly = agent.hourlyRate {
                                HStack {
                                    Text("Hourly Rate:")
                                    Spacer()
                                    Text("$\(Int(hourly))/hr")
                                        .fontWeight(.semibold)
                                        .foregroundColor(.green)
                                }
                            }
                            if let project = agent.projectRate {
                                HStack {
                                    Text("Project Rate:")
                                    Spacer()
                                    Text("$\(Int(project))")
                                        .fontWeight(.semibold)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                
                // Availability
                HStack {
                    Text("Availability:")
                        .font(.headline)
                    Spacer()
                    Text(agent.availability.rawValue.capitalized)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(availabilityColor.opacity(0.2))
                        .foregroundColor(availabilityColor)
                        .cornerRadius(8)
                }
                .padding(.horizontal)
                
                // Contact Button
                Button(action: {
                    let subscription = subscriptionManager.getSubscription(for: authManager.currentUser?.id ?? UUID())
                    if subscription.canMessageAgents {
                        showingMessage = true
                    } else {
                        // Show upgrade prompt
                    }
                }) {
                    HStack {
                        Image(systemName: "message.fill")
                        Text("Contact Agent")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationTitle(agent.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingMessage) {
            MessageComposeView(recipientId: agent.userId, recipientName: agent.displayName)
        }
    }
    
    private var availabilityColor: Color {
        switch agent.availability {
        case .available: return .green
        case .busy: return .orange
        case .unavailable: return .red
        }
    }
}

// Simple FlowLayout for skills
struct FlowLayout: View {
    let items: [String]
    let content: (String) -> AnyView
    
    init(items: [String], @ViewBuilder content: @escaping (String) -> some View) {
        self.items = items
        self.content = { AnyView(content($0)) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(items.chunked(into: 3)), id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { item in
                        content(item)
                    }
                    Spacer()
                }
            }
        }
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

