//
//  MaintenanceUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct MaintenanceUseCaseTests {
    let useCase = MaintenanceUseCase()
    
    @Test func testGetActiveRequests() async throws {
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
        let active = useCase.getActiveRequests(from: requests)
        
        // Then
        #expect(active.count == 2)
        #expect(active.allSatisfy { $0.status != .completed && $0.status != .cancelled })
    }
    
    @Test func testGetUrgentRequests() async throws {
        // Given
        let requests = [
            MaintenanceRequest(
                category: .plumbing,
                title: "Leak",
                requestDescription: "Test",
                priority: .urgent,
                createdAt: Date(),
                status: .reported
            ),
            MaintenanceRequest(
                category: .electrical,
                title: "Light",
                requestDescription: "Test",
                priority: .high,
                createdAt: Date(),
                status: .inProgress
            ),
            MaintenanceRequest(
                category: .airConditioning,
                title: "AC",
                requestDescription: "Test",
                priority: .medium,
                createdAt: Date(),
                status: .reported
            )
        ]
        
        // When
        let urgent = useCase.getUrgentRequests(from: requests)
        
        // Then
        #expect(urgent.count == 2)
        #expect(urgent.allSatisfy { $0.priority == .high || $0.priority == .urgent })
    }
    
    @Test func testGetMaintenanceStatusMessage() async throws {
        // Given
        let reportedRequest = MaintenanceRequest(
            category: .plumbing,
            title: "Leak",
            requestDescription: "Test",
            priority: .high,
            createdAt: Date(),
            status: .reported
        )
        
        let inProgressRequest = MaintenanceRequest(
            category: .electrical,
            title: "Light",
            requestDescription: "Test",
            priority: .medium,
            createdAt: Date(),
            status: .inProgress
        )
        
        // When
        let reportedMessage = useCase.getMaintenanceStatusMessage(for: reportedRequest)
        let inProgressMessage = useCase.getMaintenanceStatusMessage(for: inProgressRequest)
        
        // Then
        #expect(reportedMessage.contains("Reportado"))
        #expect(inProgressMessage.contains("andamento"))
    }
    
    @Test func testCanCreateNewRequest() async throws {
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
                status: .reported
            )
        ]
        
        // When
        let canCreate = useCase.canCreateNewRequest(from: requests)
        
        // Then
        #expect(canCreate == true) // 2 active requests < 3 limit
    }
}