//
//  WelcomeView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()
            
            // Logo and branding
            VStack(spacing: Spacing.md) {
                Image(systemName: "building.2")
                    .font(.system(size: 80))
                    .foregroundColor(.brandBlue)
                
                Text("CondoHub")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Seu condomínio na palma da mão")
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            // Demo account info (only shown in mock/demo mode)
            if DependencyContainer.shared.isUsingMockData {
                VStack(spacing: Spacing.sm) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.brandBlue)
                        Text("Conta demonstração disponível")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("E-mail: resident@condohub.app")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                        Text("Senha: Demo1234")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    .padding(Spacing.sm)
                    .background(Color.secondaryBackground)
                    .cornerRadius(CornerRadius.sm)
                }
            }
            
            // Continue button
            PrimaryButton(title: "Começar", action: onContinue)
                .accessibilityIdentifier("welcome.continue")
                .padding(.horizontal, Spacing.xl)
            
            Spacer()
        }
        .background(Color.background)
    }
}

#Preview {
    WelcomeView(onContinue: {})
}
