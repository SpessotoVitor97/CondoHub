//
//  EmergencyView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct EmergencyView: View {
    @State private var showConfirmation = false
    @State private var emergencyAction: EmergencyAction?
    
    enum EmergencyAction {
        case concierge
        case security
        case fireDepartment
        case police
        case ambulance
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.sm) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.brandRed)
                    
                    Text("Contatos de emergência")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Toque para chamar rapidamente")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                }
                .padding(.top, Spacing.xl)
                
                // Emergency buttons
                VStack(spacing: Spacing.lg) {
                    EmergencyButton(
                        title: "Portaria",
                        icon: "bell.fill",
                        color: .brandBlue
                    ) {
                        emergencyAction = .concierge
                        showConfirmation = true
                    }
                    
                    EmergencyButton(
                        title: "Segurança",
                        icon: "shield.fill",
                        color: .brandGreen
                    ) {
                        emergencyAction = .security
                        showConfirmation = true
                    }
                    
                    EmergencyButton(
                        title: "Bombeiros",
                        icon: "flame.fill",
                        color: .brandRed
                    ) {
                        emergencyAction = .fireDepartment
                        showConfirmation = true
                    }
                    
                    EmergencyButton(
                        title: "Polícia",
                        icon: "star.fill",
                        color: .brandBlue
                    ) {
                        emergencyAction = .police
                        showConfirmation = true
                    }
                    
                    EmergencyButton(
                        title: "Ambulância",
                        icon: "cross.fill",
                        color: .brandRed
                    ) {
                        emergencyAction = .ambulance
                        showConfirmation = true
                    }
                }
                .padding(.horizontal, Spacing.xl)
                
                Spacer()
            }
        }
        .navigationTitle("Emergência")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Confirmar chamada", isPresented: $showConfirmation) {
            Button("Cancelar", role: .cancel) {
                emergencyAction = nil
            }
            Button("Chamar") {
                handleEmergencyCall()
            }
        } message: {
            if let action = emergencyAction {
                Text("Deseja chamar \(action.displayName)?")
            }
        }
        .appPageBackground()
    }
    
    private func handleEmergencyCall() {
        guard let action = emergencyAction else { return }
        
        let phoneNumber = action.phoneNumber
        if let url = URL(string: "tel://\(phoneNumber)") {
            UIApplication.shared.open(url)
        }
        
        emergencyAction = nil
    }
}

struct EmergencyButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.lg) {
                ZStack {
                    Circle()
                        .fill(color)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .foregroundColor(.white)
                        .font(.title2)
                }
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Spacer()
                
                Image(systemName: "phone.fill")
                    .foregroundColor(color)
                    .font(.title2)
            }
            .padding()
            .background(Color.secondaryBackground)
            .cornerRadius(CornerRadius.lg)
            .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
}

extension EmergencyView.EmergencyAction {
    var displayName: String {
        switch self {
        case .concierge: return "a portaria"
        case .security: return "a segurança"
        case .fireDepartment: return "os bombeiros"
        case .police: return "a polícia"
        case .ambulance: return "a ambulância"
        }
    }
    
    var phoneNumber: String {
        switch self {
        case .concierge: return "5511999999999"
        case .security: return "5511999999998"
        case .fireDepartment: return "193"
        case .police: return "190"
        case .ambulance: return "192"
        }
    }
}

#Preview {
    NavigationStack {
        EmergencyView()
    }
}
