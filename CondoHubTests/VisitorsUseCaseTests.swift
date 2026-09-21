//
//  VisitorsUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct VisitorsUseCaseTests {
    let useCase = VisitorsUseCase()
    
    @Test func testGetUpcomingVisitors() async throws {
        // Given
        let now = Date()
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let futureDate = Calendar.current.date(byAdding: .day, value: 7, to: now)!
        
        let visitors = [
            Visitor(
                name: "John",
                phone: "1234567890",
                arrivalDate: pastDate,
                expirationDate: pastDate,
                status: .completed
            ),
            Visitor(
                name: "Jane",
                phone: "1234567890",
                arrivalDate: futureDate,
                expirationDate: futureDate,
                status: .pending
            ),
            Visitor(
                name: "Bob",
                phone: "1234567890",
                arrivalDate: futureDate,
                expirationDate: futureDate,
                status: .active
            )
        ]
        
        // When
        let upcoming = useCase.getUpcomingVisitors(from: visitors)
        
        // Then
        #expect(upcoming.count == 2)
        #expect(upcoming.allSatisfy { $0.arrivalDate >= now })
    }
    
    @Test func testGetActiveVisitors() async throws {
        // Given
        let now = Date()
        let oneHourAgo = Calendar.current.date(byAdding: .hour, value: -1, to: now)!
        let oneHourLater = Calendar.current.date(byAdding: .hour, value: 1, to: now)!
        
        let visitors = [
            Visitor(
                name: "John",
                phone: "1234567890",
                arrivalDate: oneHourAgo,
                expirationDate: oneHourLater,
                status: .active
            ),
            Visitor(
                name: "Jane",
                phone: "1234567890",
                arrivalDate: now,
                expirationDate: oneHourLater,
                status: .pending
            ),
            Visitor(
                name: "Bob",
                phone: "1234567890",
                arrivalDate: Calendar.current.date(byAdding: .day, value: -1, to: now)!,
                expirationDate: Calendar.current.date(byAdding: .day, value: -2, to: now)!,
                status: .completed
            )
        ]
        
        // When
        let active = useCase.getActiveVisitors(from: visitors)
        
        // Then
        #expect(active.count == 1)
        #expect(active.first?.status == .active)
    }
    
    @Test func testGetVisitorStatusMessage() async throws {
        // Given
        let pendingVisitor = Visitor(
            name: "John",
            phone: "1234567890",
            arrivalDate: Date(),
            expirationDate: Date(),
            status: .pending
        )
        
        let activeVisitor = Visitor(
            name: "Jane",
            phone: "1234567890",
            arrivalDate: Date(),
            expirationDate: Date(),
            status: .active
        )
        
        // When
        let pendingMessage = useCase.getVisitorStatusMessage(for: pendingVisitor)
        let activeMessage = useCase.getVisitorStatusMessage(for: activeVisitor)
        
        // Then
        #expect(pendingMessage.contains("pendente"))
        #expect(activeMessage.contains("ativo"))
    }
    
    @Test func testCanAddNewVisitor() async throws {
        // Given
        let now = Date()
        let oneHourAgo = Calendar.current.date(byAdding: .hour, value: -1, to: now)!
        let oneHourLater = Calendar.current.date(byAdding: .hour, value: 1, to: now)!
        
        let visitors = [
            Visitor(
                name: "John",
                phone: "1234567890",
                arrivalDate: oneHourAgo,
                expirationDate: oneHourLater,
                status: .active
            ),
            Visitor(
                name: "Jane",
                phone: "1234567890",
                arrivalDate: oneHourAgo,
                expirationDate: oneHourLater,
                status: .active
            )
        ]
        
        // When
        let canAdd = useCase.canAddNewVisitor(from: visitors)
        
        // Then
        #expect(canAdd == true) // 2 active visitors < 5 limit
    }
}