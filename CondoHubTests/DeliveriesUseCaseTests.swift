//
//  DeliveriesUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct DeliveriesUseCaseTests {
    
    let useCase = DeliveriesUseCase()
    
    @Test func testGetPendingDeliveries() async throws {
        // Given
        let deliveries = [
            Delivery(company: "Amazon", trackingNumber: "123", receivedAt: Date(), status: .received),
            Delivery(company: "Apple", trackingNumber: "456", receivedAt: Date(), status: .pickedUp),
            Delivery(company: "Google", trackingNumber: "789", receivedAt: Date(), status: .readyForPickup)
        ]
        
        // When
        let pendingDeliveries = useCase.getPendingDeliveries(from: deliveries)
        
        // Then
        #expect(pendingDeliveries.count == 2)
        #expect(pendingDeliveries.allSatisfy { $0.status != .pickedUp })
    }
    
    @Test func testGetDeliveriesByDate() async throws {
        // Given
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        let deliveries = [
            Delivery(company: "Amazon", trackingNumber: "123", receivedAt: today, status: .received),
            Delivery(company: "Apple", trackingNumber: "456", receivedAt: yesterday, status: .received),
            Delivery(company: "Google", trackingNumber: "789", receivedAt: today, status: .readyForPickup)
        ]
        
        // When
        let todayDeliveries = useCase.getDeliveriesByDate(from: deliveries, date: today)
        
        // Then
        #expect(todayDeliveries.count == 2)
        #expect(todayDeliveries.allSatisfy { Calendar.current.isDate($0.receivedAt, inSameDayAs: today) })
    }
    
    @Test func testGetDeliveryStatusMessage() async throws {
        // Given
        let delivery1 = Delivery(company: "Amazon", trackingNumber: "123", receivedAt: Date(), status: .expected)
        let delivery2 = Delivery(company: "Apple", trackingNumber: "456", receivedAt: Date(), status: .received)
        let delivery3 = Delivery(company: "Google", trackingNumber: "789", receivedAt: Date(), status: .readyForPickup)
        let delivery4 = Delivery(company: "Meta", trackingNumber: "999", receivedAt: Date(), status: .pickedUp)
        
        // When
        let message1 = useCase.getDeliveryStatusMessage(for: delivery1)
        let message2 = useCase.getDeliveryStatusMessage(for: delivery2)
        let message3 = useCase.getDeliveryStatusMessage(for: delivery3)
        let message4 = useCase.getDeliveryStatusMessage(for: delivery4)
        
        // Then
        #expect(message1 == "Aguardando chegada")
        #expect(message2 == "Recebido na portaria")
        #expect(message3 == "Pronto para retirada")
        #expect(message4 == "Retirado")
    }
}