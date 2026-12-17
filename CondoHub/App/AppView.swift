//
//  AppView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct AppView: View {
    @EnvironmentObject var authService: MockAuthService
    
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
    }
}

#Preview {
    AppView()
        .environmentObject(MockAuthService(isAuthenticated: true))
}
