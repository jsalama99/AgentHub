//
//  DataManager.swift
//  AgentHub
//
//  Manages app data (agents, projects, messages )
//

import Foundation
import SwiftUI
import Combine

class DataManager: ObservableObject {
    @Published var agents: [Agent] = []
    @Published var projects: [Project] = []
    @Published var conversations: [Conversation] = []
    @Published var messages: [UUID: [Message]] = [:]
    
    init() {
        // Always load sample agents and projects (these aren't persisted yet)
        loadSampleData()
        
        // Load persisted conversations and messages (overwrites empty arrays from sample data)
        loadDataFromLocal()
    }
    
    // Stable UUIDs for sample data so they persist across app launches
    private static let alexChenId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    private static let sarahJohnsonId = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    private static let michaelRodriguezId = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
    
    func loadSampleData() {
        // Sample agents with stable IDs
        agents = [
            Agent(
                userId: DataManager.alexChenId,
                displayName: "Alex Chen",
                bio: "AI/ML engineer with 5+ years building intelligent systems. Specialized in NLP and computer vision.",
                skills: ["Python", "TensorFlow", "PyTorch", "NLP", "Computer Vision"],
                hourlyRate: 150.0,
                experience: 5,
                location: "San Francisco, CA",
                availability: .available,
                rating: 4.8,
                reviewCount: 23,
                completedProjects: 15,
                isVerified: true
            ),
            Agent(
                userId: DataManager.sarahJohnsonId,
                displayName: "Sarah Johnson",
                bio: "Full-stack developer specializing in AI integration for web and mobile applications.",
                skills: ["JavaScript", "React", "Node.js", "OpenAI API", "LangChain"],
                hourlyRate: 120.0,
                experience: 4,
                location: "New York, NY",
                availability: .available,
                rating: 4.9,
                reviewCount: 18,
                completedProjects: 12,
                isVerified: true
            ),
            Agent(
                userId: DataManager.michaelRodriguezId,
                displayName: "Michael Rodriguez",
                bio: "AI consultant helping businesses automate workflows with custom AI agents.",
                skills: ["Python", "Automation", "RPA", "AI Agents", "Business Intelligence"],
                hourlyRate: 100.0,
                experience: 6,
                location: "Austin, TX",
                availability: .busy,
                rating: 4.7,
                reviewCount: 31,
                completedProjects: 22,
                isVerified: true
            )
        ]
        
        // Sample projects
        projects = [
            Project(
                clientId: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
                title: "AI Chatbot for Customer Support",
                description: "Looking for an experienced developer to build a custom AI chatbot for our e-commerce platform. Should integrate with our existing systems and handle common customer inquiries.",
                requiredSkills: ["Python", "NLP", "OpenAI API", "Chatbot Development"],
                budget: 5000.0,
                budgetType: .fixed,
                status: .open,
                isRemote: true
            ),
            Project(
                clientId: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!,
                title: "AI Agent for Data Analysis",
                description: "Need an AI agent that can analyze sales data and generate insights. Should be able to connect to our database and create automated reports.",
                requiredSkills: ["Python", "Data Analysis", "AI Agents", "SQL"],
                budget: 8000.0,
                budgetType: .fixed,
                status: .open,
                isRemote: true
            )
        ]
    }
    
    func searchAgents(query: String, skills: [String] = []) -> [Agent] {
        var results = agents
        
        if !query.isEmpty {
            results = results.filter { agent in
                agent.displayName.localizedCaseInsensitiveContains(query) ||
                agent.bio.localizedCaseInsensitiveContains(query)
            }
        }
        
        if !skills.isEmpty {
            results = results.filter { agent in
                skills.allSatisfy { skill in
                    agent.skills.contains { $0.localizedCaseInsensitiveContains(skill) }
                }
            }
        }
        
        return results
    }
    
    func addProject(_ project: Project) {
        projects.append(project)
    }
    
    func addAgent(_ agent: Agent) {
        agents.append(agent)
    }
    
    // MARK: - Message Persistence Methods
    
    func loadMessages(for conversationId: UUID) async {
        // If Amplify is configured, load from cloud
        // For now, messages are stored in-memory
        // The messages dictionary already holds the messages
    }
    
    func sendMessage(_ message: Message) async throws {
        // Add message to local store
        await MainActor.run {
            if messages[message.conversationId] == nil {
                messages[message.conversationId] = []
            }
            messages[message.conversationId]?.append(message)
            
            // Update conversation's last message
            if let index = conversations.firstIndex(where: { $0.id == message.conversationId }) {
                let oldConv = conversations[index]
                let updatedConv = Conversation(
                    id: oldConv.id,
                    participant1Id: oldConv.participant1Id,
                    participant2Id: oldConv.participant2Id,
                    lastMessage: message.content,
                    lastMessageTime: message.timestamp,
                    unreadCount: oldConv.unreadCount
                )
                conversations[index] = updatedConv
            }
            
            // Persist to UserDefaults
            saveDataToLocal()
        }
    }
    
    func createOrUpdateConversation(
        participant1Id: UUID,
        participant2Id: UUID,
        lastMessage: String
    ) async throws -> Conversation {
        // Check if conversation exists
        if let existing = conversations.first(where: {
            ($0.participant1Id == participant1Id && $0.participant2Id == participant2Id) ||
            ($0.participant1Id == participant2Id && $0.participant2Id == participant1Id)
        }) {
            // Update existing
            await MainActor.run {
                if let index = conversations.firstIndex(where: { $0.id == existing.id }) {
                    let updated = Conversation(
                        id: existing.id,
                        participant1Id: existing.participant1Id,
                        participant2Id: existing.participant2Id,
                        lastMessage: lastMessage,
                        lastMessageTime: Date(),
                        unreadCount: existing.unreadCount
                    )
                    conversations[index] = updated
                    saveDataToLocal()
                }
            }
            return existing
        } else {
            // Create new
            let newConv = Conversation(
                participant1Id: participant1Id,
                participant2Id: participant2Id,
                lastMessage: lastMessage,
                lastMessageTime: Date()
            )
            await MainActor.run {
                conversations.append(newConv)
                saveDataToLocal()
            }
            return newConv
        }
    }
    
    // MARK: - Conversation Management
    
    func deleteConversation(_ conversation: Conversation) {
        conversations.removeAll { $0.id == conversation.id }
        messages.removeValue(forKey: conversation.id)
        saveDataToLocal()
    }
    
    func markConversationAsRead(_ conversation: Conversation) {
        if let index = conversations.firstIndex(where: { $0.id == conversation.id }) {
            let updated = Conversation(
                id: conversation.id,
                participant1Id: conversation.participant1Id,
                participant2Id: conversation.participant2Id,
                lastMessage: conversation.lastMessage,
                lastMessageTime: conversation.lastMessageTime,
                unreadCount: 0
            )
            conversations[index] = updated
            saveDataToLocal()
        }
    }
    
    // MARK: - Data Persistence
    
    private let conversationsKey = "savedConversations"
    private let messagesKey = "savedMessages"
    
    func saveDataToLocal() {
        // Save conversations
        if let data = try? JSONEncoder().encode(conversations) {
            UserDefaults.standard.set(data, forKey: conversationsKey)
        }
        
        // Save messages - need to convert UUID keys to String
        let messagesDict: [String: [Message]] = messages.reduce(into: [:]) { result, pair in
            result[pair.key.uuidString] = pair.value
        }
        if let data = try? JSONEncoder().encode(messagesDict) {
            UserDefaults.standard.set(data, forKey: messagesKey)
        }
    }
    
    func loadDataFromLocal() {
        // Load conversations
        if let data = UserDefaults.standard.data(forKey: conversationsKey),
           let savedConversations = try? JSONDecoder().decode([Conversation].self, from: data) {
            self.conversations = savedConversations
        }
        
        // Load messages
        if let data = UserDefaults.standard.data(forKey: messagesKey),
           let savedMessages = try? JSONDecoder().decode([String: [Message]].self, from: data) {
            self.messages = savedMessages.reduce(into: [:]) { result, pair in
                if let uuid = UUID(uuidString: pair.key) {
                    result[uuid] = pair.value
                }
            }
        }
    }
}

