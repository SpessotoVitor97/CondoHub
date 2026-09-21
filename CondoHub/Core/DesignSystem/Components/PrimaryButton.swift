//
//  PrimaryButton.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isLoading: Bool = false
    var isDisabled: Bool = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .accessibilityLabel("Carregando")
                }
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isDisabled ? Color.gray.opacity(0.3) : Color.brandBlue)
            .foregroundColor(.white)
            .cornerRadius(CornerRadius.lg)
            .shadow(color: isDisabled ? Color.clear : Color.brandBlue.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .disabled(isDisabled || isLoading)
        .scaleEffect(isDisabled ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isDisabled)
        .accessibilityLabel(title)
        .accessibilityHint(isDisabled ? "Botão desabilitado" : "Toque para executar esta ação")
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryButton(title: "Confirmar", action: {})
        PrimaryButton(title: "Carregando...", action: {}, isLoading: true)
        PrimaryButton(title: "Desabilitado", action: {}, isDisabled: true)
    }
    .padding()
}
