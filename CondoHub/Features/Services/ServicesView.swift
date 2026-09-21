//
//  ServicesView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ServicesView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink(destination: VisitorsView()) {
                    ServiceRow(
                        title: "Visitantes",
                        icon: "person.badge.plus",
                        color: .brandBlue,
                        description: "Gerenciar visitantes e acessos"
                    )
                }
                
                NavigationLink(destination: DeliveriesView()) {
                    ServiceRow(
                        title: "Encomendas",
                        icon: "box",
                        color: .brandGreen,
                        description: "Acompanhar suas entregas"
                    )
                }
                
                NavigationLink(destination: MaintenanceView()) {
                    ServiceRow(
                        title: "Manutenção",
                        icon: "wrench",
                        color: .brandOrange,
                        description: "Solicitar reparos e serviços"
                    )
                }
                
                NavigationLink(destination: PaymentsView()) {
                    ServiceRow(
                        title: "Pagamentos",
                        icon: "creditcard",
                        color: .brandBlue,
                        description: "Taxas condominiais e faturas"
                    )
                }
                
                NavigationLink(destination: DocumentsView()) {
                    ServiceRow(
                        title: "Documentos",
                        icon: "doc.fill",
                        color: .brandGreen,
                        description: "Regras, atas e relatórios"
                    )
                }
                
                NavigationLink(destination: ConciergeView()) {
                    ServiceRow(
                        title: "Portaria",
                        icon: "bell",
                        color: .brandOrange,
                        description: "Falar com a portaria"
                    )
                }
                
                NavigationLink(destination: Text("Lost & Found")) {
                    ServiceRow(
                        title: "Achados e perdidos",
                        icon: "magnifyingglass",
                        color: .brandBlue,
                        description: "Itens encontrados no condomínio"
                    )
                }
                
                NavigationLink(destination: Text("Complaints")) {
                    ServiceRow(
                        title: "Reclamações e sugestões",
                        icon: "exclamationmark.bubble",
                        color: .brandGreen,
                        description: "Enviar feedback"
                    )
                }
                
                NavigationLink(destination: EmergencyView()) {
                    ServiceRow(
                        title: "Contatos de emergência",
                        icon: "phone.fill",
                        color: .brandRed,
                        description: "Números de emergência"
                    )
                }
                
                NavigationLink(destination: Text("Rules")) {
                    ServiceRow(
                        title: "Regras e regulamentos",
                        icon: "book.fill",
                        color: .brandOrange,
                        description: "Normas do condomínio"
                    )
                }
            }
            .navigationTitle("Serviços")
        }
    }
}

struct ServiceRow: View {
    let title: String
    let icon: String
    let color: Color
    let description: String
    
    var body: some View {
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
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, Spacing.xs)
    }
}

#Preview {
    ServicesView()
}
