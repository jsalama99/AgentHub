//
//  Agent.swift
//  AgentHub
//
//  Agent/Developer profile model
//

import Foundation

struct Agent: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var displayName: String
    var bio: String
    var skills: [String]
    var hourlyRate: Double?
    var projectRate: Double?
    var experience: Int // years
    var portfolioURL: String?
    var profileImageURL: String?
    var location: String?
    var availability: AvailabilityStatus
    var rating: Double
    var reviewCount: Int
    var completedProjects: Int
    var createdAt: Date
    var isVerified: Bool
    
    enum AvailabilityStatus: String, Codable {
        case available = "available"
        case busy = "busy"
        case unavailable = "unavailable"
    }
    
    init(id: UUID = UUID(), userId: UUID, displayName: String, bio: String, skills: [String] = [], hourlyRate: Double? = nil, projectRate: Double? = nil, experience: Int = 0, portfolioURL: String? = nil, profileImageURL: String? = nil, location: String? = nil, availability: AvailabilityStatus = .available, rating: Double = 0.0, reviewCount: Int = 0, completedProjects: Int = 0, createdAt: Date = Date(), isVerified: Bool = false) {
        self.id = id
        self.userId = userId
        self.displayName = displayName
        self.bio = bio
        self.skills = skills
        self.hourlyRate = hourlyRate
        self.projectRate = projectRate
        self.experience = experience
        self.portfolioURL = portfolioURL
        self.profileImageURL = profileImageURL
        self.location = location
        self.availability = availability
        self.rating = rating
        self.reviewCount = reviewCount
        self.completedProjects = completedProjects
        self.createdAt = createdAt
        self.isVerified = isVerified
    }
}

