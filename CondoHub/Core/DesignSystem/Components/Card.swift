//
//  Card.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct Card<Content: View>: View {
    let content: Content
    var padding: CGFloat = Spacing.md
    
    init(padding: CGFloat = Spacing.md, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: CornerRadius.lg, style: .continuous)
                    .fill(Color.cardBackground)
            }
            .overlay {
                RoundedRectangle(cornerRadius: CornerRadius.lg, style: .continuous)
                    .stroke(Color.border, lineWidth: 1)
            }
            .shadow(color: Color.text.opacity(0.06), radius: 18, x: 0, y: 8)
    }
}

#Preview {
    VStack(spacing: 16) {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Título do Card")
                    .font(.headline)
                Text("Conteúdo do card")
                    .font(.body)
                    .foregroundColor(.secondaryText)
            }
        }
        
        Card {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(.brandBlue)
                Text("Notificação")
                    .font(.headline)
                Spacer()
                Text("Hoje")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
        }
    }
    .padding()
}
