//
//  Project.swift
//  AgentHub
//
//  Project/Job posting model
//

import Foundation

struct Project: Identifiable, Codable {
    let id: UUID
    let clientId: UUID
    var title: String
    var description: String
    var requiredSkills: [String]
    var budget: Double?
    var budgetType: BudgetType
    var status: ProjectStatus
    var createdAt: Date
    var deadline: Date?
    var location: String?
    var isRemote: Bool
    
    enum BudgetType: String, Codable {
        case hourly = "hourly"
        case fixed = "fixed"
        case negotiable = "negotiable"
    }
    
    enum ProjectStatus: String, Codable {
        case open = "open"
        case inProgress = "in_progress"
        case completed = "completed"
        case cancelled = "cancelled"
    }
    
    init(id: UUID = UUID(), clientId: UUID, title: String, description: String, requiredSkills: [String] = [], budget: Double? = nil, budgetType: BudgetType = .negotiable, status: ProjectStatus = .open, createdAt: Date = Date(), deadline: Date? = nil, location: String? = nil, isRemote: Bool = true) {
        self.id = id
        self.clientId = clientId
        self.title = title
        self.description = description
        self.requiredSkills = requiredSkills
        self.budget = budget
        self.budgetType = budgetType
        self.status = status
        self.createdAt = createdAt
        self.deadline = deadline
        self.location = location
        self.isRemote = isRemote
    }
}

