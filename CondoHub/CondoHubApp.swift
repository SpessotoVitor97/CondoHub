//
//  CondoHubApp.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI
import SwiftData

@main
struct CondoHubApp: App {
    let persistenceController = PersistenceController.shared
    let dependencyContainer = DependencyContainer.shared
    let authService: MockAuthService = {
        // In production, this would be the real implementation
        // For now, we use the mock implementation
        return DependencyContainer.shared.authService as! MockAuthService
    }()
    
    var body: some Scene {
        WindowGroup {
            AppView()
                .environment(\.modelContext, persistenceController.container.mainContext)
                .environmentObject(authService)
        }
    }
}
