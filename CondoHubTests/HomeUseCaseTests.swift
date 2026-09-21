//
//  HomeUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct HomeUseCaseTests {
    
    let useCase = HomeUseCase()
    
    @Test func testGetGreeting() async throws {
        // Given
        let user = User(id: UUID(), name: "João", email: "joao@test.com", phone: "1234567890")
        
        // When
        let greeting = useCase.getGreeting(for: user)
        
        // Then
        #expect(greeting.contains("João"))
        #expect(greeting.contains("Bom dia") || greeting.contains("Boa tarde") || greeting.contains("Boa noite"))
    }
    
    @Test func testGetOutstandingBalance() async throws {
        // Given
        let payments = [
            Payment(id: UUID(), referenceMonth: "01/2026", amount: 500.0, dueDate: Date(), status: .paid),
            Payment(id: UUID(), referenceMonth: "02/2026", amount: 1500.0, dueDate: Date(), status: .pending),
            Payment(id: UUID(), referenceMonth: "03/2026", amount: 200.0, dueDate: Date(), status: .overdue)
        ]
        
        // When
        let balance = useCase.getOutstandingBalance(from: payments)
        
        // Then
        #expect(balance == 1700.0) // 1500 + 200
    }
    
    @Test func testGetActiveMaintenanceCount() async throws {
        // Given
        let requests = [
            MaintenanceRequest(
                category: .plumbing,
                title: "Leak",
                requestDescription: "Test",
                priority: .medium,
                createdAt: Date(),
                status: .inProgress
            ),
            MaintenanceRequest(
                category: .electrical,
                title: "Light",
                requestDescription: "Test",
                priority: .high,
                createdAt: Date(),
                status: .completed
            ),
            MaintenanceRequest(
                category: .airConditioning,
                title: "AC",
                requestDescription: "Test",
                priority: .urgent,
                createdAt: Date(),
                status: .reported
            )
        ]
        
        // When
        let count = useCase.getActiveMaintenanceCount(from: requests)
        
        // Then
        #expect(count == 2) // Only non-completed requests
    }
    
    @Test func testGetUnreadNotificationCount() async throws {
        // Given
        let notifications = [
            AppNotification(id: UUID(), title: "Test", body: "Test", isRead: true),
            AppNotification(id: UUID(), title: "Test", body: "Test", isRead: false),
            AppNotification(id: UUID(), title: "Test", body: "Test", isRead: false)
        ]
        
        // When
        let count = useCase.getUnreadNotificationCount(from: notifications)
        
        // Then
        #expect(count == 2)
    }
}