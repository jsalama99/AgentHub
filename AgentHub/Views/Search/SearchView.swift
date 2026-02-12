//
//  SearchView.swift
//  AgentHub
//
//  Search and browse agents
//

import SwiftUI

struct SearchView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var searchText = ""
    @State private var selectedSkills: [String] = []
    @State private var showingFilters = false
    
    let allSkills = ["Python", "JavaScript", "TensorFlow", "PyTorch", "OpenAI API", "NLP", "Computer Vision", "React", "Node.js", "LangChain", "Automation", "RPA"]
    
    var filteredAgents: [Agent] {
        dataManager.searchAgents(query: searchText, skills: selectedSkills)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search agents...", text: $searchText)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    Button(action: { showingFilters.toggle() }) {
                        Image(systemName: "slider.horizontal.3")
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                }
                .padding()
                
                // Selected Filters
                if !selectedSkills.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(selectedSkills, id: \.self) { skill in
                                HStack(spacing: 4) {
                                    Text(skill)
                                    Button(action: { selectedSkills.removeAll { $0 == skill } }) {
                                        Image(systemName: "xmark.circle.fill")
                                    }
                                }
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)
                }
                
                // Results
                if filteredAgents.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No agents found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Try adjusting your search or filters")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredAgents) { agent in
                        NavigationLink(destination: AgentDetailView(agent: agent)
                            .environmentObject(authManager)
                            .environmentObject(subscriptionManager)) {
                            AgentRowView(agent: agent)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Search Agents")
            .sheet(isPresented: $showingFilters) {
                FilterView(selectedSkills: $selectedSkills, allSkills: allSkills)
            }
        }
    }
}

struct AgentRowView: View {
    let agent: Agent
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(agent.displayName.prefix(1)))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(agent.displayName)
                        .font(.headline)
                    if agent.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                    }
                }
                Text(agent.bio)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption2)
                        Text(String(format: "%.1f", agent.rating))
                            .font(.caption)
                    }
                    Text("•")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    Text("\(agent.completedProjects) projects")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if let rate = agent.hourlyRate {
                    Text("$\(Int(rate))/hr")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                Text(agent.availability.rawValue.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(availabilityColor.opacity(0.2))
                    .foregroundColor(availabilityColor)
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var availabilityColor: Color {
        switch agent.availability {
        case .available: return .green
        case .busy: return .orange
        case .unavailable: return .red
        }
    }
}

struct FilterView: View {
    @Binding var selectedSkills: [String]
    let allSkills: [String]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Skills") {
                    ForEach(allSkills, id: \.self) { skill in
                        Button(action: {
                            if selectedSkills.contains(skill) {
                                selectedSkills.removeAll { $0 == skill }
                            } else {
                                selectedSkills.append(skill)
                            }
                        }) {
                            HStack {
                                Text(skill)
                                Spacer()
                                if selectedSkills.contains(skill) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

