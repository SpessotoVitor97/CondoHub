//
//  StatusBadge.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct StatusBadge: View {
    let text: String
    let color: StatusColor
    
    enum StatusColor {
        case success, warning, error, info, neutral
        
        var backgroundColor: Color {
            switch self {
            case .success: return Color.brandGreen.opacity(0.13)
            case .warning: return Color.brandOrange.opacity(0.14)
            case .error: return Color.brandRed.opacity(0.13)
            case .info: return Color.brandPrimary.opacity(0.12)
            case .neutral: return Color.tertiaryBackground
            }
        }
        
        var textColor: Color {
            switch self {
            case .success: return Color.brandGreen
            case .warning: return Color.brandOrange
            case .error: return Color.brandRed
            case .info: return Color.brandPrimary
            case .neutral: return Color.secondaryText
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color.textColor)
                .frame(width: 6, height: 6)

            Text(text)
                .font(.caption2)
                .fontWeight(.semibold)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(color.backgroundColor, in: Capsule())
        .foregroundColor(color.textColor)
        .accessibilityElement(children: .ignore)
            .accessibilityLabel("Status: \(text)")
    }
}

#Preview {
    VStack(spacing: 8) {
        StatusBadge(text: "Confirmado", color: .success)
        StatusBadge(text: "Pendente", color: .warning)
        StatusBadge(text: "Cancelado", color: .error)
        StatusBadge(text: "Em andamento", color: .info)
        StatusBadge(text: "Neutro", color: .neutral)
    }
}
