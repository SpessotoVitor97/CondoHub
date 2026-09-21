//
//  NotificationService.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import UserNotifications

protocol NotificationServiceProtocol {
    func requestPermission() async throws -> Bool
    func scheduleNotification(title: String, body: String, date: Date) async throws
    func cancelAllNotifications() async throws
    func getUnreadCount() async throws -> Int
}

class MockNotificationService: NotificationServiceProtocol {
    func requestPermission() async throws -> Bool {
        // Mock implementation - always grant permission
        return true
    }
    
    func scheduleNotification(title: String, body: String, date: Date) async throws {
        // Mock implementation - in real app, would use UNUserNotificationCenter
        print("Scheduling notification: \(title) - \(body) at \(date)")
    }
    
    func cancelAllNotifications() async throws {
        // Mock implementation
        print("Cancelling all notifications")
    }
    
    func getUnreadCount() async throws -> Int {
        // Mock implementation - would fetch from repository
        return 0
    }
}
