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
        .tint(.brandBlue)
    }
}

#Preview {
    MainTabView()
        .environmentObject(MockAuthService(isAuthenticated: true))
}
