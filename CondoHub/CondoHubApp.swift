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
    
    var body: some Scene {
        WindowGroup {
            AppView()
                .environment(\.modelContext, persistenceController.container.mainContext)
                .environmentObject(dependencyContainer.authService)
        }
    }
}
