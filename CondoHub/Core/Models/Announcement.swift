//
//  Announcement.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Announcement {
    var id: UUID
    var title: String
    var body: String
    var category: AnnouncementCategory
    var createdAt: Date
    var isRead: Bool
    var attachments: [String]
    
    init(id: UUID = UUID(), title: String, body: String, category: AnnouncementCategory, createdAt: Date = Date(), isRead: Bool = false, attachments: [String] = []) {
        self.id = id
        self.title = title
        self.body = body
        self.category = category
        self.createdAt = createdAt
        self.isRead = isRead
        self.attachments = attachments
    }
}

enum AnnouncementCategory: String, Codable, CaseIterable {
    case important = "important"
    case maintenance = "maintenance"
    case community = "community"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .important: return "Importante"
        case .maintenance: return "Manutenção"
        case .community: return "Comunidade"
        case .general: return "Geral"
        }
    }
    
    var iconName: String {
        switch self {
        case .important: return "exclamationmark.triangle"
        case .maintenance: return "wrench"
        case .community: return "person.3"
        case .general: return "info.circle"
        }
    }
    
    var color: Color {
        switch self {
        case .important: return .brandRed
        case .maintenance: return .brandOrange
        case .community: return .brandBlue
        case .general: return .gray
        }
    }
}
