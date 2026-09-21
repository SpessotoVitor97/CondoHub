//
//  EmptyState.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct EmptyState: View {
    let imageName: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(imageName: String, title: String, message: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.imageName = imageName
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: Spacing.lg) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.brandBlue.opacity(0.1), Color.brandPurple.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 120, height: 120)
                
                Image(systemName: imageName)
                    .font(.system(size: 50))
                    .foregroundColor(.brandBlue)
            }
            
            VStack(spacing: Spacing.sm) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(message)
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            if let actionTitle = actionTitle, let action = action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, Spacing.xl)
            }
        }
        .padding(Spacing.xl)
    }
}

#Preview {
    VStack {
        EmptyState(
            imageName: "tray",
            title: "Nenhum item",
            message: "Você ainda não possui itens nesta lista."
        )
        
        EmptyState(
            imageName: "calendar.badge.plus",
            title: "Sem reservas",
            message: "Faça sua primeira reserva de área comum.",
            actionTitle: "Criar reserva",
            action: {}
        )
    }
}
