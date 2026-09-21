//
//  FaceIDSetupView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct FaceIDSetupView: View {
    @EnvironmentObject var authService: MockAuthService
    @State private var isEnabling: Bool = false
    @State private var showError: Bool = false
    
    let onComplete: () -> Void
    let onSkip: () -> Void
    
    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()
            
            // Icon
            Image(systemName: "faceid")
                .font(.system(size: 80))
                .foregroundColor(.brandBlue)
            
            // Header
            VStack(spacing: Spacing.sm) {
                Text("Configure o Face ID")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Use o Face ID para acessar o app rapidamente")
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            // Buttons
            VStack(spacing: Spacing.md) {
                PrimaryButton(
                    title: "Configurar Face ID",
                    action: handleEnableFaceID,
                    isLoading: isEnabling
                )
                
                SecondaryButton(
                    title: "Agora não",
                    action: onSkip
                )
            }
            .padding(.horizontal, Spacing.xl)
            
            Spacer()
        }
        .padding(Spacing.xl)
        .background(Color.background)
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Não foi possível configurar o Face ID. Tente novamente nas configurações.")
        }
    }
    
    private func handleEnableFaceID() {
        isEnabling = true
        
        Task {
            do {
                _ = try await authService.authenticateWithFaceID()
                isEnabling = false
                onComplete()
            } catch {
                isEnabling = false
                showError = true
            }
        }
    }
}

#Preview {
    FaceIDSetupView(
        onComplete: {},
        onSkip: {}
    )
    .environmentObject(MockAuthService())
}
