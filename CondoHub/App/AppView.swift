//
//  AppView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct AppView: View {
    @EnvironmentObject var authService: AuthService
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                MainTabView()
                    .transition(.opacity)
            } else {
                AuthenticationView()
                    .transition(.opacity)
            }
        }
        .animation(AppAnimations.fade, value: authService.isAuthenticated)
        .appPageBackground()
        .task {
            await authService.refreshSessionIfNeeded()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    await authService.refreshSessionIfNeeded()
                }
            }
        }
    }
}

#Preview {
    AppView()
        .environmentObject(MockAuthService(isAuthenticated: true) as AuthService)
}
