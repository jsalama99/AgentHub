//
//  SubscriptionManager.swift
//  AgentHub
//
//  Manages user subscriptions and tier benefits
//

import Foundation
import SwiftUI
import Combine

class SubscriptionManager: ObservableObject {
    @Published var currentSubscription: Subscription?
    @Published var isLoading: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let subscriptionKey = "currentSubscription"
    
    init() {
        loadSubscription()
    }
    
    func getSubscription(for userId: UUID) -> Subscription {
        if let subscription = currentSubscription, subscription.userId == userId {
            return subscription
        }
        // Default to free tier
        return Subscription(userId: userId, tier: .free)
    }
    
    func updateSubscription(_ subscription: Subscription) {
        currentSubscription = subscription
        saveSubscription(subscription)
    }
    
    func upgradeToTier(_ tier: SubscriptionTier, for userId: UUID) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate API call
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        let subscription = Subscription(
            userId: userId,
            tier: tier,
            startDate: Date(),
            isActive: true,
            autoRenew: false
        )
        
        await MainActor.run {
            self.updateSubscription(subscription)
        }
    }
    
    private func saveSubscription(_ subscription: Subscription) {
        if let encoded = try? JSONEncoder().encode(subscription) {
            userDefaults.set(encoded, forKey: subscriptionKey)
        }
    }
    
    private func loadSubscription() {
        if let data = userDefaults.data(forKey: subscriptionKey),
           let subscription = try? JSONDecoder().decode(Subscription.self, from: data) {
            self.currentSubscription = subscription
        }
    }
}

