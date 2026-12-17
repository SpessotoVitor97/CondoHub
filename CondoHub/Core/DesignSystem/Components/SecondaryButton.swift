//
//  SecondaryButton.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
                .foregroundColor(.brandPrimary)
                .overlay {
                    RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous)
                        .stroke(Color.border, lineWidth: 1)
                }
        }
        .disabled(isDisabled)
        .buttonStyle(.plain)
        .animation(AppAnimations.fast, value: isDisabled)
    }
}

#Preview {
    VStack(spacing: 16) {
        SecondaryButton(title: "Cancelar", action: {})
        SecondaryButton(title: "Desabilitado", action: {}, isDisabled: true)
    }
    .padding()
}
