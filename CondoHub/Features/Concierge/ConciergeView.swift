//
//  ConciergeView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ConciergeView: View {
    @State private var selectedTab: ConciergeTab = .services
    @State private var serviceType: ServiceType = .general
    
    enum ConciergeTab: String, CaseIterable {
        case services = "Serviços"
        case contact = "Contato"
    }
    
    enum ServiceType: String, CaseIterable {
        case general = "general"
        case maintenance = "maintenance"
        case emergency = "emergency"
        case information = "information"
        
        var displayName: String {
            switch self {
            case .general: return "Geral"
            case .maintenance: return "Manutenção"
            case .emergency: return "Emergência"
            case .information: return "Informações"
            }
        }
        
        var iconName: String {
            switch self {
            case .general: return "questionmark.circle"
            case .maintenance: return "wrench"
            case .emergency: return "exclamationmark.triangle"
            case .information: return "info.circle"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                Picker("Tab", selection: $selectedTab) {
                    ForEach(ConciergeTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    switch selectedTab {
                    case .services:
                        servicesView
                    case .contact:
                        contactView
                    }
                }
            }
            .navigationTitle("Portaria")
            .navigationBarTitleDisplayMode(.large)
        }
        .appPageBackground()
    }
    
    private var servicesView: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                // Service type selector
                Picker("Tipo de serviço", selection: $serviceType) {
                    ForEach(ServiceType.allCases, id: \.self) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                
                // Service options
                VStack(spacing: Spacing.md) {
                    ServiceCard(
                        icon: "phone",
                        title: "Chamar portaria",
                        description: "Fale diretamente com a portaria"
                    ) {
                        // Call action
                    }
                    
                    ServiceCard(
                        icon: "message",
                        title: "Enviar mensagem",
                        description: "Envie uma mensagem para a equipe"
                    ) {
                        // Message action
                    }
                    
                    ServiceCard(
                        icon: "person.badge.key",
                        title: "Solicitar acesso",
                        description: "Autorize entrada de visitantes"
                    ) {
                        // Access action
                    }
                    
                    ServiceCard(
                        icon: "exclamationmark.bubble",
                        title: "Reportar problema",
                        description: "Comunique situações de emergência"
                    ) {
                        // Report action
                    }
                }
                .padding(Spacing.md)
            }
        }
    }
    
    private var contactView: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Contact card
                Card {
                    VStack(spacing: Spacing.md) {
                        ZStack {
                            Circle()
                                .fill(Color.brandBlue.opacity(0.15))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "person.fill")
                                .foregroundColor(.brandBlue)
                                .font(.largeTitle)
                        }
                        
                        Text("Portaria CondoHub")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                        
                        Text("Disponível 24h")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                }
                .padding(.horizontal, Spacing.md)
                
                // Contact options
                VStack(spacing: Spacing.md) {
                    ContactButton(
                        icon: "phone.fill",
                        title: "Ligar",
                        subtitle: "(11) 1234-5678",
                        color: .brandGreen
                    ) {
                        // Call action
                    }
                    
                    ContactButton(
                        icon: "message.fill",
                        title: "WhatsApp",
                        subtitle: "(11) 98765-4321",
                        color: Color(red: 0.2, green: 0.6, blue: 0.3)
                    ) {
                        // WhatsApp action
                    }
                    
                    ContactButton(
                        icon: "envelope.fill",
                        title: "Email",
                        subtitle: "portaria@condohub.com",
                        color: .brandBlue
                    ) {
                        // Email action
                    }
                }
                .padding(.horizontal, Spacing.md)
                
                // Location info
                Card {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Localização")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "location.fill")
                                .foregroundColor(.brandRed)
                            Text("Entrada Principal - Torre A")
                                .font(.body)
                                .foregroundColor(.text)
                        }
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .padding(.vertical, Spacing.md)
        }
    }
}

// MARK: - Service Card
struct ServiceCard: View {
    let icon: String
    let title: String
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Card {
                HStack(spacing: Spacing.md) {
                    ZStack {
                        Circle()
                            .fill(Color.brandBlue.opacity(0.15))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: icon)
                            .foregroundColor(.brandBlue)
                            .font(.title2)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondaryText)
                }
            }
        }
    }
}

// MARK: - Contact Button
struct ContactButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.text)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondaryText)
            }
            .padding()
            .background(Color.secondaryBackground)
            .cornerRadius(CornerRadius.md)
        }
    }
}

#Preview {
    NavigationStack {
        ConciergeView()
    }
}
