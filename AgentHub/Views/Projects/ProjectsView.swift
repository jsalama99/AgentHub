//
//  ProjectsView.swift
//  AgentHub
//
//  View and manage projects
//

import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingNewProject = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(dataManager.projects) { project in
                    NavigationLink(destination: ProjectDetailView(project: project)) {
                        ProjectRowView(project: project)
                    }
                }
            }
            .navigationTitle("Projects")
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

struct ProjectRowView: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(project.title)
                    .font(.headline)
                Spacer()
                Text(project.status.rawValue.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.2))
                    .foregroundColor(statusColor)
                    .cornerRadius(8)
            }
            
            Text(project.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                if let budget = project.budget {
                    Text("$\(Int(budget))")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                Spacer()
                if project.isRemote {
                    Label("Remote", systemImage: "location.slash")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        switch project.status {
        case .open: return .green
        case .inProgress: return .blue
        case .completed: return .gray
        case .cancelled: return .red
        }
    }
}

struct ProjectDetailView: View {
    let project: Project
    @State private var showingBidSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(project.title)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text(project.status.rawValue.capitalized)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(statusColor.opacity(0.2))
                            .foregroundColor(statusColor)
                            .cornerRadius(8)
                        
                        if project.isRemote {
                            Label("Remote", systemImage: "location.slash")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.headline)
                    Text(project.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Required Skills")
                        .font(.headline)
                    FlowLayout(items: project.requiredSkills) { skill in
                        Text(skill)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.purple.opacity(0.1))
                            .foregroundColor(.purple)
                            .cornerRadius(8)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Budget")
                        .font(.headline)
                    if let budget = project.budget {
                        Text("$\(Int(budget))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        Text(project.budgetType.rawValue.capitalized)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Negotiable")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let deadline = project.deadline {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Deadline")
                            .font(.headline)
                        Text(deadline, style: .date)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Bid Button
                if project.status == .open {
                    Button(action: { showingBidSheet = true }) {
                        HStack {
                            Image(systemName: "hammer.fill")
                            Text("Place a Bid")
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
                    .padding(.top, 8)
                }
            }
            .padding()
        }
        .navigationTitle("Project Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingBidSheet) {
            BidProposalView(project: project)
        }
    }
    
    private var statusColor: Color {
        switch project.status {
        case .open: return .green
        case .inProgress: return .blue
        case .completed: return .gray
        case .cancelled: return .red
        }
    }
}

struct BidProposalView: View {
    let project: Project
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var dataManager: DataManager
    
    @State private var hourlyRate = ""
    @State private var proposalDetails = ""
    @State private var isSubmitting = false
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(project.title)
                            .font(.headline)
                        if let budget = project.budget {
                            Text("Project Budget: $\(Int(budget))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Project")
                }
                
                Section {
                    HStack {
                        Text("$")
                            .foregroundColor(.secondary)
                        TextField("Enter your hourly rate", text: $hourlyRate)
                            .keyboardType(.decimalPad)
                        Text("/hr")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Hourly Rate")
                } footer: {
                    Text("Enter the rate you'd like to charge for this project")
                }
                
                Section {
                    TextEditor(text: $proposalDetails)
                        .frame(minHeight: 150)
                } header: {
                    Text("Proposal Details")
                } footer: {
                    Text("Describe your approach, relevant experience, and why you're the best fit for this project")
                }
            }
            .navigationTitle("Submit Proposal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: submitBid) {
                        if isSubmitting {
                            ProgressView()
                        } else {
                            Text("Submit")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(hourlyRate.isEmpty || proposalDetails.isEmpty || isSubmitting)
                }
            }
            .alert("Proposal Submitted!", isPresented: $showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your proposal has been submitted successfully. The client will review it and get back to you.")
            }
        }
    }
    
    private func submitBid() {
        isSubmitting = true
        
        // Simulate API call
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            
            await MainActor.run {
                isSubmitting = false
                showSuccessAlert = true
            }
        }
    }
}

struct NewProjectView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    
    @State private var title = ""
    @State private var description = ""
    @State private var budget = ""
    @State private var budgetType: Project.BudgetType = .negotiable
    @State private var isRemote = true
    @State private var selectedSkills: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    let allSkills = ["Python", "JavaScript", "TensorFlow", "PyTorch", "OpenAI API", "NLP", "Computer Vision", "React", "Node.js", "LangChain", "Automation", "RPA"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Project Details") {
                    TextField("Project Title", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Budget") {
                    TextField("Budget Amount", text: $budget)
                        .keyboardType(.decimalPad)
                    Picker("Budget Type", selection: $budgetType) {
                        Text("Hourly").tag(Project.BudgetType.hourly)
                        Text("Fixed").tag(Project.BudgetType.fixed)
                        Text("Negotiable").tag(Project.BudgetType.negotiable)
                    }
                }
                
                Section("Requirements") {
                    Toggle("Remote Work", isOn: $isRemote)
                    
                    NavigationLink("Required Skills") {
                        SkillSelectionView(selectedSkills: $selectedSkills, allSkills: allSkills)
                    }
                }
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Post") {
                        Task {
                            await postProject()
                        }
                    }
                    .disabled(title.isEmpty || description.isEmpty || isLoading)
                }
            }
        }
    }
    
    private func postProject() async {
        isLoading = true
        errorMessage = nil
        
        defer {
            Task { @MainActor in
                isLoading = false
            }
        }
        
        let project = Project(
            clientId: authManager.currentUser?.id ?? UUID(),
            title: title,
            description: description,
            requiredSkills: selectedSkills,
            budget: Double(budget),
            budgetType: budgetType,
            isRemote: isRemote
        )
        
        do {
            try await dataManager.addProject(project)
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

struct SkillSelectionView: View {
    @Binding var selectedSkills: [String]
    let allSkills: [String]
    
    var body: some View {
        List {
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
        .navigationTitle("Select Skills")
    }
}


