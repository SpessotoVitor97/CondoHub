//
//  DeliveriesUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Use case for deliveries business logic
/// Follows Single Responsibility Principle: handles only delivery-related business operations
protocol DeliveriesUseCaseProtocol {
    func getPendingDeliveries(from deliveries: [Delivery]) -> [Delivery]
    func getDeliveriesByDate(from deliveries: [Delivery], date: Date) -> [Delivery]
    func getDeliveryStatusMessage(for delivery: Delivery) -> String
}

class DeliveriesUseCase: DeliveriesUseCaseProtocol {
    
    func getPendingDeliveries(from deliveries: [Delivery]) -> [Delivery] {
        return deliveries.filter { $0.status != .pickedUp }
    }
    
    func getDeliveriesByDate(from deliveries: [Delivery], date: Date) -> [Delivery] {
        let calendar = Calendar.current
        return deliveries.filter { calendar.isDate($0.receivedAt, inSameDayAs: date) }
    }
    
    func getDeliveryStatusMessage(for delivery: Delivery) -> String {
        switch delivery.status {
        case .expected:
            return "Aguardando chegada"
        case .received:
            return "Recebido na portaria"
        case .readyForPickup:
            return "Pronto para retirada"
        case .pickedUp:
            return "Retirado"
        }
    }
}