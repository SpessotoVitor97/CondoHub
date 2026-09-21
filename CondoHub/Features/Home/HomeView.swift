//
//  HomeView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI
import Foundation

struct HomeView: View {
    @StateObject private var coordinatorViewModel: HomeCoordinatorViewModel
    
    init(coordinatorViewModel: HomeCoordinatorViewModel? = nil) {
        if let coordinatorViewModel = coordinatorViewModel {
            self._coordinatorViewModel = StateObject(wrappedValue: coordinatorViewModel)
        } else {
            // Use default DependencyContainer if no viewModel provided
            let container = DependencyContainer.shared
            self._coordinatorViewModel = StateObject(wrappedValue: container.homeCoordinatorViewModel)
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if coordinatorViewModel.isLoading {
                    LoadingView(message: "Carregando...")
                        .accessibilityLabel("Carregando dados da tela inicial")
                        .accessibilityHint("Aguarde enquanto as informações são carregadas")
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.lg) {
                            // Header
                            headerSection
                                .accessibilityLabel("Informações do apartamento")
                            
                            // Important Alert
                            if let announcement = coordinatorViewModel.announcementsViewModel.importantAnnouncement {
                                importantAlertCard(announcement)
                                    .accessibilityLabel("Aviso importante: \(announcement.title)")
                                    .accessibilityHint("Toque para ver detalhes do aviso")
                            }
                            
                            // Quick Actions
                            quickActionsSection
                                .accessibilityLabel("Ações rápidas")
                                .accessibilityHint("Acesso rápido a funcionalidades principais")
                            
                            // Apartment Summary
                            apartmentSummarySection
                            
                            // Deliveries
                            if !coordinatorViewModel.deliveriesViewModel.recentDeliveries.isEmpty {
                                recentDeliveriesSection
                            }
                            
                            // Upcoming
                            if !coordinatorViewModel.upcomingViewModel.upcomingItems.isEmpty {
                                upcomingSection
                            }
                            
                            // Announcements
                            if !coordinatorViewModel.announcementsViewModel.recentAnnouncements.isEmpty {
                                announcementsSection
                            }
                        }
                        .padding(Spacing.md)
                    }
                }
            }
            .navigationTitle("Início")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    notificationButton
                }
            }
            .task {
                await coordinatorViewModel.loadAllData()
            }
            .refreshable {
                await coordinatorViewModel.loadAllData()
            }
        }
        .sheet(item: $coordinatorViewModel.selectedAnnouncement) { announcement in
            AnnouncementDetailView(announcement: announcement)
        }
        .sheet(isPresented: $coordinatorViewModel.showVisitorSheet) {
            // Visitor registration sheet
            EmptyState(imageName: "person.badge.plus", title: "Registro de Visitantes", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showReservationSheet) {
            // Reservation sheet
            EmptyState(imageName: "calendar.badge.plus", title: "Reservas", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showMaintenanceSheet) {
            // Maintenance sheet
            EmptyState(imageName: "wrench", title: "Manutenção", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showDeliverySheet) {
            // Delivery sheet
            EmptyState(imageName: "box", title: "Encomendas", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showPaymentSheet) {
            // Payment sheet
            EmptyState(imageName: "creditcard", title: "Pagamentos", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showConciergeSheet) {
            // Concierge sheet
            EmptyState(imageName: "bell", title: "Portaria", message: "Funcionalidade em desenvolvimento")
        }
        .sheet(isPresented: $coordinatorViewModel.showNotificationSheet) {
            // Notification sheet
            EmptyState(imageName: "bell.badge", title: "Notificações", message: "Funcionalidade em desenvolvimento")
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(coordinatorViewModel.summaryViewModel.greetingText)
                    .font(.title2)
                    .fontWeight(.bold)
                
                if let apartment = coordinatorViewModel.summaryViewModel.userApartment {
                    Text("Apartamento \(apartment.number)")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
            
            Spacer()
            
            // Profile avatar with gradient
            Button {
                coordinatorViewModel.summaryViewModel.navigateToProfile()
            } label: {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Color.brandBlue, Color.brandPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 50, height: 50)
                        .shadow(color: Color.brandBlue.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "person.fill")
                        .foregroundColor(.white)
                        .font(.title3)
                }
            }
        }
        .padding(.horizontal, Spacing.sm)
    }
    
    // MARK: - Important Alert
    private func importantAlertCard(_ announcement: Announcement) -> some View {
        Button {
            coordinatorViewModel.selectAnnouncement(announcement)
        } label: {
            Card {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.brandOrange)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(announcement.title)
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        Text("Toque para ver detalhes")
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
    
    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Ações rápidas")
                .font(.headline)
                .foregroundColor(.text)
                .padding(.horizontal, Spacing.sm)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: Spacing.md) {
                QuickActionButton(
                    title: "Registrar visitante",
                    icon: "person.badge.plus",
                    color: .brandBlue
                ) {
                    coordinatorViewModel.showVisitorRegistration()
                }
                
                QuickActionButton(
                    title: "Reservar área",
                    icon: "calendar.badge.plus",
                    color: .brandGreen
                ) {
                    coordinatorViewModel.showReservationCreation()
                }
                
                QuickActionButton(
                    title: "Manutenção",
                    icon: "wrench",
                    color: .brandOrange
                ) {
                    coordinatorViewModel.showMaintenanceRequest()
                }
                
                QuickActionButton(
                    title: "Encomendas",
                    icon: "box",
                    color: .brandBlue
                ) {
                    coordinatorViewModel.showDeliveryManagement()
                }
                
                QuickActionButton(
                    title: "Pagamentos",
                    icon: "creditcard",
                    color: .brandGreen
                ) {
                    coordinatorViewModel.showPaymentManagement()
                }
                
                QuickActionButton(
                    title: "Portaria",
                    icon: "bell",
                    color: .brandOrange
                ) {
                    coordinatorViewModel.showConcierge()
                }
            }
            .padding(.horizontal, Spacing.sm)
        }
    }
    
    // MARK: - Apartment Summary
    private var apartmentSummarySection: some View {
        Card {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Resumo do apartamento")
                    .font(.headline)
                    .foregroundColor(.text)
                
                HStack(spacing: Spacing.lg) {
                    SummaryItem(
                        title: "Saldo devedor",
                        value: Formatter.shared.formatCurrency(coordinatorViewModel.summaryViewModel.outstandingBalance),
                        icon: "creditcard",
                        color: .brandRed
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    SummaryItem(
                        title: "Manutenção ativa",
                        value: "\(coordinatorViewModel.summaryViewModel.activeMaintenanceCount)",
                        icon: "wrench",
                        color: .brandOrange
                    )
                }
            }
        }
        .padding(.horizontal, Spacing.sm)
    }
    
    // MARK: - Recent Deliveries
    private var recentDeliveriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Encomendas recentes")
                .font(.headline)
                .foregroundColor(.text)
                .padding(.horizontal, Spacing.sm)
            
            ForEach(coordinatorViewModel.deliveriesViewModel.recentDeliveries.prefix(2), id: \.id) { delivery in
                DeliveryCard(delivery: delivery)
                    .padding(.horizontal, Spacing.sm)
            }
        }
    }
    
    // MARK: - Upcoming
    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Próximos")
                .font(.headline)
                .foregroundColor(.text)
                .padding(.horizontal, Spacing.sm)
            
            ForEach(coordinatorViewModel.upcomingViewModel.upcomingItems.prefix(3), id: \.id) { item in
                UpcomingCard(item: item)
                    .padding(.horizontal, Spacing.sm)
            }
        }
    }
    
    // MARK: - Announcements
    private var announcementsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Anúncios")
                .font(.headline)
                .foregroundColor(.text)
                .padding(.horizontal, Spacing.sm)
            
            ForEach(coordinatorViewModel.announcementsViewModel.recentAnnouncements.prefix(3), id: \.id) { announcement in
                AnnouncementCard(announcement: announcement)
                    .padding(.horizontal, Spacing.sm)
            }
        }
    }
    
    // MARK: - Notification Button
    private var notificationButton: some View {
        Button {
            coordinatorViewModel.showNotifications()
        } label: {
            ZStack {
                Image(systemName: "bell")
                    .foregroundColor(.text)
                
                if coordinatorViewModel.unreadNotificationCount > 0 {
                    Circle()
                        .fill(Color.brandRed)
                        .frame(width: 8, height: 8)
                        .offset(x: 8, y: -8)
                }
            }
        }
    }
}

// MARK: - Supporting Views
struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [color.opacity(0.2), color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 60, height: 60)
                        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                .scaleEffect(isPressed ? 0.95 : 1.0)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

struct SummaryItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)
            
            Text(value)
                .font(.headline)
                .foregroundColor(.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DeliveryCard: View {
    let delivery: Delivery
    
    var body: some View {
        Card {
            HStack(spacing: Spacing.md) {
                Image(systemName: "box.fill")
                    .foregroundColor(.brandBlue)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(delivery.company)
                        .font(.headline)
                        .foregroundColor(.text)
                    
                    Text(Formatter.shared.formatRelativeDate(delivery.receivedAt))
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                StatusBadge(text: delivery.status.displayName, color: statusColor)
            }
        }
    }
    
    private var statusColor: StatusBadge.StatusColor {
        switch delivery.status {
        case .expected: return .warning
        case .received: return .info
        case .readyForPickup: return .success
        case .pickedUp: return .neutral
        }
    }
}



struct UpcomingCard: View {
    let item: UpcomingItem
    
    var body: some View {
        Card {
            HStack(spacing: Spacing.md) {
                Image(systemName: item.icon)
                    .foregroundColor(item.color)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundColor(.text)
                    
                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                Text(Formatter.shared.formatRelativeDate(item.date))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
        }
    }
}

struct AnnouncementCard: View {
    let announcement: Announcement
    
    var body: some View {
        Card {
            HStack(spacing: Spacing.md) {
                Image(systemName: announcement.category.iconName)
                    .foregroundColor(Color(announcement.category.color))
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(announcement.title)
                        .font(.headline)
                        .foregroundColor(.text)
                    
                    Text(Formatter.shared.formatRelativeDate(announcement.createdAt))
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                if !announcement.isRead {
                    Circle()
                        .fill(Color.brandBlue)
                        .frame(width: 8, height: 8)
                }
            }
        }
    }
}

struct AnnouncementDetailView: View {
    let announcement: Announcement
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        HStack {
                            Image(systemName: announcement.category.iconName)
                                .foregroundColor(Color(announcement.category.color))
                                .font(.title2)
                            
                            Text(announcement.category.displayName)
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                        
                        Text(announcement.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(Formatter.shared.formatDateTime(announcement.createdAt))
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Divider()
                    
                    // Body
                    Text(announcement.body)
                        .font(.body)
                        .foregroundColor(.text)
                }
                .padding(Spacing.xl)
            }
            .navigationTitle("Anúncio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    let container = DependencyContainer.shared
    return HomeView(coordinatorViewModel: container.homeCoordinatorViewModel)
}
