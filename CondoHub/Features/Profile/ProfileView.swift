//
//  ProfileView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: MockAuthService
    
    var body: some View {
        NavigationStack {
            List {
                // User info section
                Section {
                    HStack(spacing: Spacing.md) {
                        Circle()
                            .fill(Color.secondaryBackground)
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .foregroundColor(.secondaryText)
                                    .font(.title2)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authService.currentUser?.name ?? "Morador")
                                .font(.headline)
                                .foregroundColor(.text)
                            
                            Text(authService.currentUser?.email ?? "")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                    }
                    .padding(.vertical, Spacing.xs)
                }
                
                // My Apartment
                Section("Meu apartamento") {
                    NavigationLink(destination: Text("Apartment Details")) {
                        HStack {
                            Image(systemName: "building.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Informações do apartamento")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Household")) {
                        HStack {
                            Image(systemName: "person.2.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Moradores")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Vehicles")) {
                        HStack {
                            Image(systemName: "car.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Veículos")
                                .foregroundColor(.text)
                        }
                    }
                }
                
                // Settings
                Section("Configurações") {
                    NavigationLink(destination: Text("Notifications")) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Notificações")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Language")) {
                        HStack {
                            Image(systemName: "globe")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Idioma")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Appearance")) {
                        HStack {
                            Image(systemName: "paintbrush.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Aparência")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Privacy")) {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Privacidade")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Security")) {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Segurança")
                                .foregroundColor(.text)
                        }
                    }
                }
                
                // Support
                Section("Suporte") {
                    NavigationLink(destination: Text("Help Center")) {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Central de ajuda")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Contact Concierge")) {
                        HStack {
                            Image(systemName: "phone.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Contatar portaria")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Report Problem")) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Reportar problema")
                                .foregroundColor(.text)
                        }
                    }
                }
                
                // Account
                Section("Conta") {
                    NavigationLink(destination: Text("Terms")) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Termos de uso")
                                .foregroundColor(.text)
                        }
                    }
                    
                    NavigationLink(destination: Text("Privacy Policy")) {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(.brandBlue)
                                .frame(width: 30)
                            
                            Text("Política de privacidade")
                                .foregroundColor(.text)
                        }
                    }
                    
                    Button(action: handleSignOut) {
                        HStack {
                            Image(systemName: "arrow.right.square.fill")
                                .foregroundColor(.brandRed)
                                .frame(width: 30)
                            
                            Text("Sair")
                                .foregroundColor(.brandRed)
                        }
                    }
                }
            }
            .navigationTitle("Perfil")
        }
    }
    
    private func handleSignOut() {
        Task {
            try? await authService.signOut()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(MockAuthService(isAuthenticated: true))
}
