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
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .accessibilityLabel("Carregando")
                }
                Text(title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isDisabled ? Color.tertiaryBackground : Color.brandPrimary, in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
            .foregroundColor(isDisabled ? .secondaryText : .white)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
            .shadow(color: isDisabled ? .clear : Color.brandPrimary.opacity(0.18), radius: 12, x: 0, y: 6)
        }
        .disabled(isDisabled || isLoading)
        .buttonStyle(.plain)
        .animation(AppAnimations.fast, value: isDisabled)
        .accessibilityLabel(title)
        .accessibilityHint(isDisabled ? "Botão desabilitado" : "Toque para continuar")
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
