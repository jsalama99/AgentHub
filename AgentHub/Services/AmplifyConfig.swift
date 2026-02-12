//
//  AmplifyConfig.swift
//  AgentHub
//
//  Amplify configuration helper
//

import Foundation
import Amplify
import AWSCognitoAuthPlugin
import AWSAPIPlugin

class AmplifyConfig {
    private static var isConfigured = false
    
    static func configure() {
        // Check if amplifyconfiguration.json exists (legacy format)
        guard Bundle.main.path(forResource: "amplifyconfiguration", ofType: "json") != nil else {
            print("⚠️ Warning: amplifyconfiguration.json not found in app bundle.")
            print("⚠️ The app will use sample data until you run 'amplify push' to deploy the backend.")
            print("⚠️ To set up AWS backend, follow the instructions in QUICK_START.md")
            isConfigured = false
            return
        }
        
        do {
            // Add plugins
            try Amplify.add(plugin: AWSCognitoAuthPlugin())
            try Amplify.add(plugin: AWSAPIPlugin())
            
            // Configure Amplify - it will automatically find amplifyconfiguration.json
            try Amplify.configure()
            
            isConfigured = true
            print("✅ Amplify configured successfully")
        } catch {
            print("❌ Failed to initialize Amplify: \(error)")
            print("⚠️ The app will use sample data until Amplify is properly configured.")
            print("⚠️ Make sure you've run 'amplify push' and added amplifyconfiguration.json to your Xcode project.")
            isConfigured = false
        }
    }
    
    static func isAmplifyConfigured() -> Bool {
        return isConfigured && Bundle.main.path(forResource: "amplifyconfiguration", ofType: "json") != nil
    }
}



