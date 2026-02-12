//
//  AgentHubApp.swift
//  AgentHub
//
//  Created by Jonathan Salama on 11/25/25.
//

import SwiftUI

@main
struct AgentHubApp: App {
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var subscriptionManager = SubscriptionManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(subscriptionManager)
        }
    }
}
