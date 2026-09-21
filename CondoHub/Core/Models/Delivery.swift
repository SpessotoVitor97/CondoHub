//
//  Delivery.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct DeliveryDTO: Codable {
    let id: UUID
    let recipientName: String
    let packageType: String
    let deliveryDate: String
    let status: String
    let carrier: String
    let trackingNumber: String
    let notes: String?
    
    func toModel() -> Delivery {
        let dateFormatter = ISO8601DateFormatter()
        let deliveryDate = dateFormatter.date(from: self.deliveryDate) ?? Date()
        
        // Map status from JSON to enum
        let deliveryStatus: DeliveryStatus
        switch status.lowercased() {
        case "pending":
            deliveryStatus = .received
        case "delivered":
            deliveryStatus = .pickedUp
        default:
            deliveryStatus = .received
        }
        
        return Delivery(
            id: id,
            company: carrier,
            trackingNumber: trackingNumber,
            receivedAt: deliveryDate,
            status: deliveryStatus,
            pickupAt: deliveryStatus == .pickedUp ? deliveryDate : nil
        )
    }
}

@Model
final class Delivery {
    var id: UUID
    var company: String
    var trackingNumber: String
    var receivedAt: Date
    var status: DeliveryStatus
    var pickupAt: Date?
    
    init(id: UUID = UUID(), company: String, trackingNumber: String, receivedAt: Date, status: DeliveryStatus = .received, pickupAt: Date? = nil) {
        self.id = id
        self.company = company
        self.trackingNumber = trackingNumber
        self.receivedAt = receivedAt
        self.status = status
        self.pickupAt = pickupAt
    }
}

enum DeliveryStatus: String, Codable, CaseIterable {
    case expected = "expected"
    case received = "received"
    case readyForPickup = "ready_for_pickup"
    case pickedUp = "picked_up"
    
    var displayName: String {
        switch self {
        case .expected: return "Esperado"
        case .received: return "Recebido"
        case .readyForPickup: return "Pronto para retirada"
        case .pickedUp: return "Retirado"
        }
    }
}
