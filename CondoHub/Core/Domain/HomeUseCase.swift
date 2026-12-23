//
//  HomeUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Use case for home screen business logic
/// Follows Single Responsibility Principle: handles only home-related business operations
protocol HomeUseCaseProtocol {
    func getGreeting(for user: User?) -> String
    func getOutstandingBalance(from payments: [Payment]) -> Double
    func getActiveMaintenanceCount(from requests: [MaintenanceRequest]) -> Int
    func getUnreadNotificationCount(from notifications: [AppNotification]) -> Int
    func getImportantAnnouncement(from announcements: [Announcement]) -> Announcement?
    func getRecentDeliveries(from deliveries: [Delivery]) -> [Delivery]
    func getUpcomingItems(from visitors: [Visitor], reservations: [Reservation], maintenanceRequests: [MaintenanceRequest]) -> [UpcomingItem]
    func getRecentAnnouncements(from announcements: [Announcement]) -> [Announcement]
}

class HomeUseCase: HomeUseCaseProtocol {
    
    func getGreeting(for user: User?) -> String {
        guard let userName = user?.name else {
            return "Olá"
        }
        
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "Bom dia, \(userName)"
        } else if hour < 18 {
            return "Boa tarde, \(userName)"
        } else {
            return "Boa noite, \(userName)"
        }
    }
    
    func getOutstandingBalance(from payments: [Payment]) -> Double {
        return payments.filter { $0.status == .pending || $0.status == .overdue }
            .reduce(0) { $0 + $1.amount }
    }
    
    func getActiveMaintenanceCount(from requests: [MaintenanceRequest]) -> Int {
        return requests.filter { $0.status != .completed && $0.status != .cancelled }
            .count
    }
    
    func getUnreadNotificationCount(from notifications: [AppNotification]) -> Int {
        return notifications.filter { !$0.isRead }
            .count
    }
    
    func getImportantAnnouncement(from announcements: [Announcement]) -> Announcement? {
        return announcements.first { $0.category == .important }
    }
    
    func getRecentDeliveries(from deliveries: [Delivery]) -> [Delivery] {
        return deliveries.filter { $0.status != .pickedUp }
            .sorted { $0.receivedAt > $1.receivedAt }
    }
    
    func getUpcomingItems(from visitors: [Visitor], reservations: [Reservation], maintenanceRequests: [MaintenanceRequest]) -> [UpcomingItem] {
        var items: [UpcomingItem] = []
        
        // Add upcoming visitors
        for visitor in visitors.prefix(2) {
            items.append(UpcomingItem(
                id: visitor.id,
                title: visitor.name,
                subtitle: "Visitante",
                date: visitor.arrivalDate,
                icon: "person.fill",
                color: .brandBlue
            ))
        }
        
        // Add upcoming reservations
        for reservation in reservations.prefix(2) {
            items.append(UpcomingItem(
                id: reservation.id,
                title: reservation.area.displayName,
                subtitle: "Reserva",
                date: reservation.startDate,
                icon: "calendar",
                color: .brandGreen,
                timeZone: reservation.facilityTimeZone
            ))
        }
        
        // Add upcoming maintenance
        for maintenance in maintenanceRequests.prefix(1) {
            if let scheduledAt = maintenance.scheduledAt {
                items.append(UpcomingItem(
                    id: maintenance.id,
                    title: maintenance.title,
                    subtitle: "Manutenção",
                    date: scheduledAt,
                    icon: "wrench.fill",
                    color: .brandOrange
                ))
            }
        }
        
        return items.sorted { $0.date < $1.date }
    }
    
    func getRecentAnnouncements(from announcements: [Announcement]) -> [Announcement] {
        return announcements.filter { !$0.isRead }
            .sorted { $0.createdAt > $1.createdAt }
    }
}