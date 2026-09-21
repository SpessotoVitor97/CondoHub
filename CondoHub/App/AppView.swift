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
        MainTabView()
    }
}

#Preview {
    AppView()
        .environmentObject(MockAuthService(isAuthenticated: true))
}
