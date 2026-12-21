//
//  NotificationPermissionView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct NotificationPermissionView: View {
    @EnvironmentObject var authService: MockAuthService
    @State private var isRequesting: Bool = false
    
    let notificationService = MockNotificationService()
    let onComplete: () -> Void
    
    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()
            
            // Icon
            Image(systemName: "bell.badge")
                .font(.system(size: 80))
                .foregroundColor(.brandBlue)
            
            // Header
            VStack(spacing: Spacing.sm) {
                Text("Ative as notificações")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Receba alertas sobre encomendas, visitantes e avisos do condomínio")
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            // Button
            PrimaryButton(
                title: "Ativar notificações",
                action: handleRequestPermission,
                isLoading: isRequesting
            )
            .padding(.horizontal, Spacing.xl)
            
            // Skip option
            Button("Agora não") {
                handleSkip()
            }
            .accessibilityIdentifier("notifications.skip")
            .font(.caption)
            .foregroundColor(.secondaryText)
            
            Spacer()
        }
        .padding(Spacing.xl)
        .background(Color.background)
    }
    
    private func handleRequestPermission() {
        isRequesting = true
        
        Task {
            let granted = try? await notificationService.requestPermission()
            isRequesting = false
            onComplete()
        }
    }
    
    private func handleSkip() {
        Task {
            onComplete()
        }
    }
}

#Preview {
    NotificationPermissionView(onComplete: {})
        .environmentObject(MockAuthService())
}
