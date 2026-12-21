//
//  MainTabView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    
    enum Tab: Int, CaseIterable {
        case home
        case services
        case reservations
        case community
        case profile
        
        var title: String {
            switch self {
            case .home: return "Início"
            case .services: return "Serviços"
            case .reservations: return "Reservas"
            case .community: return "Comunidade"
            case .profile: return "Perfil"
            }
        }
        
        var iconName: String {
            switch self {
            case .home: return "house.fill"
            case .services: return "square.grid.2x2.fill"
            case .reservations: return "calendar"
            case .community: return "person.3.fill"
            case .profile: return "person.fill"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(Tab.home.title, systemImage: Tab.home.iconName)
                }
                .tag(Tab.home)
            
            ServicesView()
                .tabItem {
                    Label(Tab.services.title, systemImage: Tab.services.iconName)
                }
                .tag(Tab.services)
            
            ReservationsView()
                .tabItem {
                    Label(Tab.reservations.title, systemImage: Tab.reservations.iconName)
                }
                .tag(Tab.reservations)
            
            CommunityView()
                .tabItem {
                    Label(Tab.community.title, systemImage: Tab.community.iconName)
                }
                .tag(Tab.community)
            
            ProfileView()
                .tabItem {
                    Label(Tab.profile.title, systemImage: Tab.profile.iconName)
                }
                .tag(Tab.profile)
        }
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            tabBar
        }
        .tint(.brandPrimary)
        .background(Color.background.ignoresSafeArea())
    }

    private var tabBar: some View {
        HStack(spacing: 4) {
            ForEach(Tab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab

                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 19, weight: isSelected ? .semibold : .regular))
                            .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(isSelected ? .brandPrimary : .secondaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.brandPrimary.opacity(0.1))
                        }
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityIdentifier("tab.\(tab)")
                .accessibilityValue(isSelected ? "Selecionado" : "")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(6)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(Color.border, lineWidth: 1)
        }
        .shadow(color: Color.text.opacity(0.1), radius: 14, x: 0, y: 5)
        .padding(.horizontal, Spacing.page)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background {
            Color.background.opacity(0.98)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(MockAuthService(isAuthenticated: true) as AuthService)
}
