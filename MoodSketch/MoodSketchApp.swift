//
//  MoodSketchApp.swift
//  MoodSketch
//
//  Created by Claude AI
//

import SwiftUI
import FirebaseCore

@main
struct MoodSketchApp: App {
    @StateObject private var authService = FirebaseAuthService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared

    init() {
        // Configure Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }

    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                MainTabView()
                    .onAppear {
                        // Link user with RevenueCat
                        if let userId = authService.userId {
                            subscriptionService.setUserId(userId)
                        }
                    }
            } else {
                AuthenticationView()
            }
        }
    }
}
