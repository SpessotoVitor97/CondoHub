//
//  Notification.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class AppNotification {
    var id: UUID
    var title: String
    var body: String
    var date: Date
    var type: NotificationType
    var isRead: Bool
    
    init(id: UUID = UUID(), title: String, body: String, date: Date = Date(), type: NotificationType = .general, isRead: Bool = false) {
        self.id = id
        self.title = title
        self.body = body
        self.date = date
        self.type = type
        self.isRead = isRead
    }
}

enum NotificationType: String, Codable, CaseIterable {
    case delivery = "delivery"
    case maintenance = "maintenance"
    case reservation = "reservation"
    case announcement = "announcement"
    case visitor = "visitor"
    case payment = "payment"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .delivery: return "Entrega"
        case .maintenance: return "Manutenção"
        case .reservation: return "Reserva"
        case .announcement: return "Anúncio"
        case .visitor: return "Visitante"
        case .payment: return "Pagamento"
        case .general: return "Geral"
        }
    }
    
    var iconName: String {
        switch self {
        case .delivery: return "cube.box.fill"
        case .maintenance: return "wrench"
        case .reservation: return "calendar"
        case .announcement: return "megaphone"
        case .visitor: return "person"
        case .payment: return "creditcard"
        case .general: return "bell"
        }
    }
}
