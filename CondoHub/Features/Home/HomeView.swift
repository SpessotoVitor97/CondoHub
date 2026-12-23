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
                if coordinatorViewModel.isLoading && !coordinatorViewModel.hasLoaded {
                    LoadingView(message: "Preparando a visão do seu lar", style: .skeleton)
                        .accessibilityLabel("Carregando dados da tela inicial")
                        .accessibilityHint("Aguarde enquanto as informações são carregadas")
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Spacing.section) {
                            headerSection
                                .padding(.top, Spacing.sm)

                            if let error = coordinatorViewModel.error {
                                ErrorBanner(error: error) {
                                    coordinatorViewModel.clearError()
                                }
                            }

                            residenceCard

                            if let announcement = coordinatorViewModel.announcementsViewModel.importantAnnouncement {
                                importantAlertCard(announcement)
                                    .accessibilityLabel("Aviso importante: \(announcement.title)")
                                    .accessibilityHint("Toque para ver detalhes do aviso")
                            }

                            quickActionsSection
                                .accessibilityLabel("Ações rápidas")
                                .accessibilityHint("Acesso rápido a funcionalidades principais")

                            if !coordinatorViewModel.deliveriesViewModel.recentDeliveries.isEmpty {
                                recentDeliveriesSection
                            }

                            if !coordinatorViewModel.upcomingViewModel.upcomingItems.isEmpty {
                                upcomingSection
                            }

                            if !coordinatorViewModel.announcementsViewModel.recentAnnouncements.isEmpty {
                                announcementsSection
                            }
                        }
                        .padding(.horizontal, Spacing.page)
                        .padding(.bottom, Spacing.xxl)
                    }
                    .scrollIndicators(.hidden)
                    .refreshable {
                        await coordinatorViewModel.loadAllData()
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await coordinatorViewModel.loadAllData()
            }
        }
        .appPageBackground()
        .sheet(item: $coordinatorViewModel.selectedAnnouncement) { announcement in
            AnnouncementDetailView(announcement: announcement)
        }
        .sheet(
            isPresented: $coordinatorViewModel.showVisitorSheet,
            onDismiss: refreshDashboard
        ) {
            VisitorsView(showsCloseButton: true)
        }
        .sheet(
            isPresented: $coordinatorViewModel.showReservationSheet,
            onDismiss: refreshDashboard
        ) {
            ReservationsView(showsCloseButton: true)
        }
        .sheet(
            isPresented: $coordinatorViewModel.showMaintenanceSheet,
            onDismiss: refreshDashboard
        ) {
            MaintenanceView(showsCloseButton: true)
        }
        .sheet(
            isPresented: $coordinatorViewModel.showDeliverySheet,
            onDismiss: refreshDashboard
        ) {
            DeliveriesView(showsCloseButton: true)
        }
        .sheet(isPresented: $coordinatorViewModel.showNotificationSheet) {
            NotificationsView(showsCloseButton: true)
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("CONDOHUB  /  RESIDÊNCIA")
                    .font(.caption2.weight(.bold))
                    .tracking(1.5)
                    .foregroundColor(.brandPrimary)

                Text(coordinatorViewModel.summaryViewModel.greetingText)
                    .font(.title1)
                    .foregroundColor(.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                if let apartment = coordinatorViewModel.summaryViewModel.userApartment {
                    Text("\(apartment.building) · apartamento \(apartment.number)")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                        .accessibilityIdentifier("home.apartment")
                }
            }

            Spacer(minLength: 0)

            notificationButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var residenceCard: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                Label("RESUMO DA RESIDÊNCIA", systemImage: "sparkle")
                    .font(.caption2.weight(.bold))
                    .tracking(1.2)
                    .foregroundColor(.white.opacity(0.78))

                Spacer()

                Image(systemName: "building.2.crop.circle.fill")
                    .font(.system(size: 34, weight: .light))
                    .foregroundColor(.white.opacity(0.7))
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(coordinatorViewModel.summaryViewModel.userApartment?.building ?? "Seu condomínio")
                    .font(.title2)
                    .foregroundColor(.white)

                if let apartment = coordinatorViewModel.summaryViewModel.userApartment {
                    Text("Apartamento \(apartment.number) · \(apartment.floor)º andar")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.72))
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.16))
                .frame(height: 1)

            HStack(alignment: .bottom, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("SALDO EM ABERTO")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundColor(.white.opacity(0.68))

                    Text(Formatter.shared.formatCurrency(coordinatorViewModel.summaryViewModel.outstandingBalance))
                        .font(Typography.data)
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: Spacing.xs) {
                    Text("EM ANDAMENTO")
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundColor(.white.opacity(0.68))

                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text("\(coordinatorViewModel.summaryViewModel.activeMaintenanceCount)")
                            .font(Typography.data)
                            .foregroundColor(.white)
                        Text("solicitações")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.72))
                    }
                }
            }
        }
        .padding(Spacing.lg)
        .background {
            GeometryReader { geometry in
                ZStack(alignment: .topTrailing) {
                    Color.primaryGradient

                    Circle()
                        .fill(Color.white.opacity(0.045))
                        .frame(width: geometry.size.width * 0.8)
                        .offset(x: geometry.size.width * 0.31, y: -geometry.size.width * 0.34)

                    Circle()
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        .frame(width: geometry.size.width * 0.53)
                        .offset(x: geometry.size.width * 0.2, y: -geometry.size.width * 0.16)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: CornerRadius.xl, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: Color.brandFill.opacity(0.2), radius: 22, x: 0, y: 12)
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
            SectionHeader(title: "Acesso rápido", subtitle: "O que você precisa hoje")

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Spacing.sm),
                GridItem(.flexible(), spacing: Spacing.sm)
            ], spacing: Spacing.sm) {
                QuickActionButton(
                    title: "Registrar visitante",
                    icon: "person.badge.plus",
                    color: .brandBlue
                ) {
                    coordinatorViewModel.showVisitorRegistration()
                }
                .accessibilityIdentifier("home.registerVisitor")
                
                QuickActionButton(
                    title: "Reservar área",
                    icon: "calendar.badge.plus",
                    color: .brandGreen
                ) {
                    coordinatorViewModel.showReservationCreation()
                }
                .accessibilityIdentifier("home.createReservation")
                
                QuickActionButton(
                    title: "Manutenção",
                    icon: "wrench",
                    color: .brandOrange
                ) {
                    coordinatorViewModel.showMaintenanceRequest()
                }
                
                QuickActionButton(
                    title: "Encomendas",
                    icon: "cube.box.fill",
                    color: .brandBlue
                ) {
                    coordinatorViewModel.showDeliveryManagement()
                }
            }
        }
    }

    private func refreshDashboard() {
        Task { await coordinatorViewModel.loadAllData() }
    }
    
    // MARK: - Recent Deliveries
    private var recentDeliveriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(
                title: "Encomendas",
                subtitle: "Suas entregas mais recentes",
                actionTitle: "Ver tudo",
                action: coordinatorViewModel.showDeliveryManagement
            )

            ForEach(coordinatorViewModel.deliveriesViewModel.recentDeliveries.prefix(2), id: \.id) { delivery in
                DeliveryCard(delivery: delivery)
            }
        }
    }
    
    // MARK: - Upcoming
    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(title: "Na agenda", subtitle: "O que vem pela frente")

            ForEach(coordinatorViewModel.upcomingViewModel.upcomingItems.prefix(3), id: \.id) { item in
                UpcomingCard(item: item)
            }
        }
    }
    
    // MARK: - Announcements
    private var announcementsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(title: "Mural", subtitle: "Novidades do condomínio")

            ForEach(coordinatorViewModel.announcementsViewModel.recentAnnouncements.prefix(3), id: \.id) { announcement in
                Button {
                    coordinatorViewModel.selectAnnouncement(announcement)
                } label: {
                    AnnouncementCard(announcement: announcement)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Notification Button
    private var notificationButton: some View {
        Button {
            coordinatorViewModel.showNotifications()
        } label: {
            ZStack(alignment: .topTrailing) {
                IconBadge(icon: "bell", color: .brandPrimary, size: 48)
                
                if coordinatorViewModel.unreadNotificationCount > 0 {
                    Circle()
                        .fill(Color.brandRed)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(Color.background, lineWidth: 2))
                        .offset(x: 1, y: 1)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            coordinatorViewModel.unreadNotificationCount > 0
                ? "Notificações, \(coordinatorViewModel.unreadNotificationCount) não lidas"
                : "Notificações"
        )
    }
}

// MARK: - Supporting Views
struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: Spacing.sm) {
                IconBadge(icon: icon, color: color, size: 42)

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.tertiaryText)
            }
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous)
                    .stroke(Color.border, lineWidth: 1)
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(title)
        .accessibilityHint("Abre \(title.lowercased())")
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
                Image(systemName: "cube.box.fill")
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
                
                Text(Formatter.shared.formatRelativeDate(item.date, timeZone: item.timeZone))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
        }
    }
}

private extension AnnouncementCategory {
    var tint: Color {
        switch self {
        case .important: return .brandRed
        case .maintenance: return .brandOrange
        case .community: return .brandBlue
        case .general: return .gray
        }
    }
}

struct AnnouncementCard: View {
    let announcement: Announcement
    
    var body: some View {
        Card {
            HStack(spacing: Spacing.md) {
                Image(systemName: announcement.category.iconName)
                    .foregroundColor(announcement.category.tint)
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
                                .foregroundColor(announcement.category.tint)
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
        .appPageBackground()
    }
}

#Preview {
    let container = DependencyContainer.shared
    return HomeView(coordinatorViewModel: container.homeCoordinatorViewModel)
}
