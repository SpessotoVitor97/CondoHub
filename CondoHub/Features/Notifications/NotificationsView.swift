//
//  NotificationsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var notifications: [AppNotification] = []
    @State private var isLoading = false
    @State private var error: AppError?
    private let showsCloseButton: Bool
    
    let dependencyContainer = DependencyContainer.shared

    init(showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    LoadingView(message: "Carregando notificações...")
                } else if let error {
                    ErrorView(
                        error: error,
                        onRetry: { Task { await loadNotifications() } }
                    )
                } else if notifications.isEmpty {
                    EmptyState(
                        imageName: "bell",
                        title: "Nenhuma notificação",
                        message: "Você não tem notificações no momento."
                    )
                } else {
                    List {
                        ForEach(notifications, id: \.id) { notification in
                            Card(padding: 0) {
                                NotificationRow(notification: notification)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color.background)
                }
            }
            .navigationTitle("Notificações")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if showsCloseButton {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Fechar") { dismiss() }
                            .accessibilityIdentifier("feature.close")
                    }
                }
            }
            .task {
                await loadNotifications()
            }
            .refreshable {
                await loadNotifications()
            }
        }
        .appPageBackground()
    }
    
    private func loadNotifications() async {
        isLoading = true
        error = nil
        do {
            notifications = try await dependencyContainer.notificationRepository.getNotifications()
        } catch {
            self.error = .dataError("Não foi possível carregar as notificações")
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