//
//  MainTabView.swift
//  AgentHub
//
//  Main tab navigation
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var dataManager = DataManager()
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if authManager.selectedRole == .hiring {
                // Client/Hiring view
                ClientTabView(dataManager: dataManager)
            } else {
                // Developer view
                DeveloperTabView(dataManager: dataManager)
            }
        }
    }
}

// MARK: - Client Tab View (Hiring)
struct ClientTabView: View {
    @ObservedObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MyProjectsView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .tabItem {
                    Label("My Projects", systemImage: "briefcase.fill")
                }
                .tag(0)
            
            SearchView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Find Agents", systemImage: "magnifyingglass")
                }
                .tag(1)
            
            MessagesView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Messages", systemImage: "message.fill")
                }
                .tag(2)
            
            ProfileView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(3)
        }
    }
}

// MARK: - Developer Tab View
struct DeveloperTabView: View {
    @ObservedObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            BrowseProjectsView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Browse Projects", systemImage: "briefcase.fill")
                }
                .tag(1)
            
            MessagesView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Messages", systemImage: "message.fill")
                }
                .tag(2)
            
            ProfileView()
                .environmentObject(dataManager)
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(3)
        }
    }
}

// MARK: - My Projects View (for Clients)
struct MyProjectsView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingNewProject = false
    
    var myProjects: [Project] {
        dataManager.projects.filter { $0.clientId == authManager.currentUser?.id }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if myProjects.isEmpty {
                    VStack(spacing: 24) {
                        Image(systemName: "briefcase.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No projects yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Create your first project to find AI developers")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { showingNewProject = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Create New Project")
                            }
                            .fontWeight(.semibold)
                            .padding()
                            .frame(maxWidth: 250)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                } else {
                    List {
                        ForEach(myProjects) { project in
                            NavigationLink(destination: ProjectDetailView(project: project)) {
                                ProjectRowView(project: project)
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Projects")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewProject = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewProject) {
                NewProjectView()
                    .environmentObject(dataManager)
                    .environmentObject(authManager)
            }
        }
    }
}

// MARK: - Browse Projects View (for Developers)
struct BrowseProjectsView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var searchText = ""
    @State private var selectedSkillFilter: String?
    
    let skillFilters = ["All", "Python", "JavaScript", "TensorFlow", "OpenAI API", "NLP", "Automation"]
    
    var filteredProjects: [Project] {
        var projects = dataManager.projects.filter { $0.status == .open }
        
        if !searchText.isEmpty {
            projects = projects.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let skill = selectedSkillFilter, skill != "All" {
            projects = projects.filter { $0.requiredSkills.contains(skill) }
        }
        
        return projects
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Skill filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(skillFilters, id: \.self) { skill in
                            Button(action: {
                                if selectedSkillFilter == skill {
                                    selectedSkillFilter = nil
                                } else {
                                    selectedSkillFilter = skill
                                }
                            }) {
                                Text(skill)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedSkillFilter == skill ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(selectedSkillFilter == skill ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                
                if filteredProjects.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No projects found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Try adjusting your filters")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List(filteredProjects) { project in
                        NavigationLink(destination: ProjectDetailView(project: project)) {
                            ProjectRowView(project: project)
                        }
                    }
                }
            }
            .navigationTitle("Browse Projects")
            .searchable(text: $searchText, prompt: "Search projects...")
        }
    }
}
