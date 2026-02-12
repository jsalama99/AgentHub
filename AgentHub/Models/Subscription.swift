//
//  Subscription.swift
//  AgentHub
//
//  Subscription model for monetization
//

import Foundation

enum SubscriptionTier: String, Codable {
    case free = "free"
    case basic = "basic"
    case professional = "professional"
    case enterprise = "enterprise"
}

struct Subscription: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var tier: SubscriptionTier
    var startDate: Date
    var endDate: Date?
    var isActive: Bool
    var autoRenew: Bool
    
    init(id: UUID = UUID(), userId: UUID, tier: SubscriptionTier = .free, startDate: Date = Date(), endDate: Date? = nil, isActive: Bool = true, autoRenew: Bool = false) {
        self.id = id
        self.userId = userId
        self.tier = tier
        self.startDate = startDate
        self.endDate = endDate
        self.isActive = isActive
        self.autoRenew = autoRenew
    }
    
    // Subscription benefits based on tier
    var maxActiveProjects: Int {
        switch tier {
        case .free: return 1
        case .basic: return 5
        case .professional: return 20
        case .enterprise: return -1 // unlimited
        }
    }
    
    var canMessageAgents: Bool {
        tier != .free
    }
    
    var canPostProjects: Bool {
        true // All tiers can post projects
    }
    
    var maxProfileViews: Int {
        switch tier {
        case .free: return 10
        case .basic: return 100
        case .professional: return 1000
        case .enterprise: return -1 // unlimited
        }
    }
}

