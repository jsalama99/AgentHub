//
//  SubscriptionView.swift
//  AgentHub
//
//  Subscription plans and management
//

import SwiftUI

struct SubscriptionView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var selectedTier: SubscriptionTier = .free
    @State private var isUpgrading = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @Environment(\.dismiss) var dismiss
    
    let tiers: [SubscriptionTier] = [.free, .basic, .professional, .enterprise]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Choose Your Plan")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // Show current subscription
                if let currentSubscription = subscriptionManager.currentSubscription {
                    HStack {
                        Text("Current Plan:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(currentSubscription.tier.rawValue.capitalized)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                ForEach(tiers, id: \.self) { tier in
                    SubscriptionTierCard(
                        tier: tier,
                        isSelected: selectedTier == tier,
                        isCurrentTier: subscriptionManager.currentSubscription?.tier == tier,
                        onSelect: { selectedTier = tier }
                    )
                }
                
                Button(action: upgradeSubscription) {
                    HStack {
                        if isUpgrading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Upgrade to \(selectedTier.rawValue.capitalized)")
                                .fontWeight(.semibold)
                        }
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
                .disabled(isUpgrading || selectedTier == subscriptionManager.currentSubscription?.tier)
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Success", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Your subscription has been upgraded to \(selectedTier.rawValue.capitalized)!")
        }
        .alert("Error", isPresented: $showErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Set the selected tier to the user's current subscription level
            if let currentTier = subscriptionManager.currentSubscription?.tier {
                selectedTier = currentTier
            }
        }
    }
    
    private func upgradeSubscription() {
        guard let userId = authManager.currentUser?.id else {
            errorMessage = "Please sign in to upgrade your subscription"
            showErrorAlert = true
            return
        }
        
        // Don't allow upgrading to the same tier
        if selectedTier == subscriptionManager.currentSubscription?.tier {
            return
        }
        
        isUpgrading = true
        
        Task {
            do {
                try await subscriptionManager.upgradeToTier(selectedTier, for: userId)
                await MainActor.run {
                    isUpgrading = false
                    showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    isUpgrading = false
                    errorMessage = error.localizedDescription
                    showErrorAlert = true
                }
            }
        }
    }
}

struct SubscriptionTierCard: View {
    let tier: SubscriptionTier
    let isSelected: Bool
    let isCurrentTier: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tier.rawValue.capitalized)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(priceText)
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if isCurrentTier {
                        Text("Current")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    } else if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title2)
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    FeatureRow(text: "Active Projects: \(maxProjectsText)")
                    FeatureRow(text: "Profile Views: \(maxViewsText)")
                    FeatureRow(text: messagingText)
                    if tier == .professional || tier == .enterprise {
                        FeatureRow(text: "Priority Support")
                    }
                    if tier == .enterprise {
                        FeatureRow(text: "Custom Features")
                        FeatureRow(text: "Dedicated Account Manager")
                    }
                }
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal)
    }
    
    private var priceText: String {
        switch tier {
        case .free: return "Free"
        case .basic: return "$9.99/month"
        case .professional: return "$29.99/month"
        case .enterprise: return "Contact Us"
        }
    }
    
    private var maxProjectsText: String {
        let subscription = Subscription(userId: UUID(), tier: tier)
        if subscription.maxActiveProjects == -1 {
            return "Unlimited"
        }
        return "\(subscription.maxActiveProjects)"
    }
    
    private var maxViewsText: String {
        let subscription = Subscription(userId: UUID(), tier: tier)
        if subscription.maxProfileViews == -1 {
            return "Unlimited"
        }
        return "\(subscription.maxProfileViews)"
    }
    
    private var messagingText: String {
        let subscription = Subscription(userId: UUID(), tier: tier)
        return subscription.canMessageAgents ? "Unlimited Messaging" : "Messaging Unavailable"
    }
}

struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark")
                .foregroundColor(.green)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

