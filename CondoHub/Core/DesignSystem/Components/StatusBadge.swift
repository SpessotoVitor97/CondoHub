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
            case .success: return Color.brandGreen.opacity(0.15)
            case .warning: return Color.brandOrange.opacity(0.15)
            case .error: return Color.brandRed.opacity(0.15)
            case .info: return Color.brandBlue.opacity(0.15)
            case .neutral: return Color.gray.opacity(0.15)
            }
        }
        
        var textColor: Color {
            switch self {
            case .success: return Color.brandGreen
            case .warning: return Color.brandOrange
            case .error: return Color.brandRed
            case .info: return Color.brandBlue
            case .neutral: return Color.gray
            }
        }
    }
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.backgroundColor)
            .foregroundColor(color.textColor)
            .cornerRadius(CornerRadius.sm)
            .accessibilityLabel("Status: \(text)")
            .accessibilityHint(text)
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
