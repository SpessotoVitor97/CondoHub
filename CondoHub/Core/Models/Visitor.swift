//
//  Visitor.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct VisitorDTO: Codable {
    let id: UUID
    let name: String
    let phone: String
    let arrivalDate: String
    let expirationDate: String
    let vehicle: String?
    let accessCode: String
    let status: VisitorStatus
    let visitorType: VisitorType
    let notes: String?
    
    func toModel() -> Visitor {
        let dateFormatter = ISO8601DateFormatter()
        let arrivalDate = dateFormatter.date(from: self.arrivalDate) ?? Date()
        let expirationDate = dateFormatter.date(from: self.expirationDate) ?? Date()
        
        return Visitor(
            id: id,
            name: name,
            phone: phone,
            arrivalDate: arrivalDate,
            expirationDate: expirationDate,
            vehicle: vehicle,
            accessCode: accessCode,
            status: status,
            visitorType: visitorType,
            notes: notes
        )
    }
}

@Model
final class Visitor {
    var id: UUID
    var name: String
    var phone: String
    var arrivalDate: Date
    var expirationDate: Date
    var vehicle: String?
    var accessCode: String
    var status: VisitorStatus
    var visitorType: VisitorType
    var notes: String?
    
    init(id: UUID = UUID(), name: String, phone: String, arrivalDate: Date, expirationDate: Date, vehicle: String? = nil, accessCode: String = "", status: VisitorStatus = .pending, visitorType: VisitorType = .guest, notes: String? = nil) {
        self.id = id
        self.name = name
        self.phone = phone
        self.arrivalDate = arrivalDate
        self.expirationDate = expirationDate
        self.vehicle = vehicle
        self.accessCode = accessCode
        self.status = status
        self.visitorType = visitorType
        self.notes = notes
    }
}

enum VisitorStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case active = "active"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pendente"
        case .active: return "Ativo"
        case .completed: return "Concluído"
        case .cancelled: return "Cancelado"
        }
    }
}

enum VisitorType: String, Codable, CaseIterable {
    case guest = "guest"
    case delivery = "delivery"
    case service = "service"
    case family = "family"
    
    var displayName: String {
        switch self {
        case .guest: return "Convidado"
        case .delivery: return "Entrega"
        case .service: return "Serviço"
        case .family: return "Família"
        }
    }
}
