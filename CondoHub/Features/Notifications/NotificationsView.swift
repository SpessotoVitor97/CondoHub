//
//  NotificationsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct NotificationsView: View {
    @State private var notifications: [AppNotification] = []
    @State private var isLoading = false
    
    let dependencyContainer = DependencyContainer.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    LoadingView(message: "Carregando notificações...")
                } else if notifications.isEmpty {
                    EmptyState(
                        imageName: "bell",
                        title: "Nenhuma notificação",
                        message: "Você não tem notificações no momento."
                    )
                } else {
                    List {
                        ForEach(notifications, id: \.id) { notification in
                            NotificationRow(notification: notification)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notificações")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await loadNotifications()
            }
            .refreshable {
                await loadNotifications()
            }
        }
    }
    
    private func loadNotifications() async {
        isLoading = true
        do {
            notifications = try await dependencyContainer.notificationRepository.getNotifications()
        } catch {
            // Handle error
        }
        isLoading = false
    }
}

// MARK: - Notification Row
struct NotificationRow: View {
    let notification: AppNotification
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(typeColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: notification.type.iconName)
                    .foregroundColor(typeColor)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(notification.body)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                    .lineLimit(2)
                
                Text(Formatter.shared.formatRelativeDate(notification.date))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            if !notification.isRead {
                Circle()
                    .fill(Color.brandBlue)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, Spacing.sm)
    }
    
    private var typeColor: Color {
        switch notification.type {
        case .visitor: return Color.brandBlue
        case .delivery: return Color.brandGreen
        case .maintenance: return Color.brandOrange
        case .payment: return Color.brandRed
        case .announcement: return Color(red: 0.6, green: 0.0, blue: 0.8)
        case .general: return Color.gray
        case .reservation: return Color(red: 0.6, green: 0.4, blue: 0.0)
        }
    }
}

#Preview {
    NavigationStack {
        NotificationsView()
    }
}