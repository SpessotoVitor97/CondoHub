//
//  NotificationRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol NotificationRepositoryProtocol {
    func getNotifications() async throws -> [AppNotification]
    func getNotification(id: UUID) async throws -> AppNotification
    func markAsRead(id: UUID) async throws
    func markAllAsRead() async throws
    func getUnreadCount() async throws -> Int
    func getUnreadNotifications() async throws -> [AppNotification]
}

class MockNotificationRepository: NotificationRepositoryProtocol {
    private var notifications: [AppNotification] = []
    
    init() {
        // Initialize with demo notifications from MockDataFactory
        self.notifications = MockDataFactory.createMockNotifications()
    }
    
    func getNotifications() async throws -> [AppNotification] {
        return notifications.sorted { $0.date > $1.date }
    }
    
    func getNotification(id: UUID) async throws -> AppNotification {
        guard let notification = notifications.first(where: { $0.id == id }) else {
            throw NSError(domain: "NotificationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Notification not found"])
        }
        return notification
    }
    
    func markAsRead(id: UUID) async throws {
        guard let index = notifications.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "NotificationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Notification not found"])
        }
        notifications[index].isRead = true
    }
    
    func markAllAsRead() async throws {
        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }
    
    func getUnreadCount() async throws -> Int {
        return notifications.filter { !$0.isRead }.count
    }
    
    func getUnreadNotifications() async throws -> [AppNotification] {
        return notifications.filter { !$0.isRead }
    }
}
