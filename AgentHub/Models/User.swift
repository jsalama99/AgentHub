//
//  User.swift
//  AgentHub
//
//  User model for authentication and profile management
//

import Foundation

enum UserType: String, Codable {
    case developer = "developer"
    case client = "client"
    case both = "both"
}

struct User: Identifiable, Codable {
    let id: UUID
    var email: String
    var name: String
    var userType: UserType
    var profileImageURL: String?
    var createdAt: Date
    var isVerified: Bool
    
    init(id: UUID = UUID(), email: String, name: String, userType: UserType, profileImageURL: String? = nil, createdAt: Date = Date(), isVerified: Bool = false) {
        self.id = id
        self.email = email
        self.name = name
        self.userType = userType
        self.profileImageURL = profileImageURL
        self.createdAt = createdAt
        self.isVerified = isVerified
    }
}

