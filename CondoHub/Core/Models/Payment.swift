//
//  Payment.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct PaymentDTO: Codable {
    let id: UUID
    let referenceMonth: String
    let amount: Double
    let dueDate: String
    let paidDate: String?
    let status: PaymentStatus
    let paymentMethod: PaymentMethod?
    
    func toModel() -> Payment {
        let dateFormatter = ISO8601DateFormatter()
        let dueDate = dateFormatter.date(from: self.dueDate) ?? Date()
        let paidDate = self.paidDate != nil ? dateFormatter.date(from: self.paidDate!) : nil
        
        return Payment(
            id: id,
            referenceMonth: referenceMonth,
            amount: amount,
            dueDate: dueDate,
            paidDate: paidDate,
            status: status,
            paymentMethod: paymentMethod
        )
    }
}

@Model
final class Payment {
    var id: UUID
    var referenceMonth: String
    var amount: Double
    var dueDate: Date
    var paidDate: Date?
    var status: PaymentStatus
    var paymentMethod: PaymentMethod?
    
    init(id: UUID = UUID(), referenceMonth: String, amount: Double, dueDate: Date, paidDate: Date? = nil, status: PaymentStatus = .pending, paymentMethod: PaymentMethod? = nil) {
        self.id = id
        self.referenceMonth = referenceMonth
        self.amount = amount
        self.dueDate = dueDate
        self.paidDate = paidDate
        self.status = status
        self.paymentMethod = paymentMethod
    }
}

enum PaymentStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case paid = "paid"
    case overdue = "overdue"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pendente"
        case .paid: return "Pago"
        case .overdue: return "Atrasado"
        case .cancelled: return "Cancelado"
        }
    }
}

enum PaymentMethod: String, Codable, CaseIterable {
    case pix = "pix"
    case creditCard = "credit_card"
    case bankSlip = "bank_slip"
    
    var displayName: String {
        switch self {
        case .pix: return "Pix"
        case .creditCard: return "Cartão de crédito"
        case .bankSlip: return "Boleto"
        }
    }
}
