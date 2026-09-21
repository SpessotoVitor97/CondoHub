//
//  CommunityPost.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class CommunityPost {
    var id: UUID
    var title: String
    var body: String
    var category: CommunityCategory
    var authorName: String
    var authorApartment: String
    var createdAt: Date
    var isReported: Bool
    var imageUrl: String?
    
    init(id: UUID = UUID(), title: String, body: String, category: CommunityCategory, authorName: String, authorApartment: String, createdAt: Date = Date(), isReported: Bool = false, imageUrl: String? = nil) {
        self.id = id
        self.title = title
        self.body = body
        self.category = category
        self.authorName = authorName
        self.authorApartment = authorApartment
        self.createdAt = createdAt
        self.isReported = isReported
        self.imageUrl = imageUrl
    }
}

enum CommunityCategory: String, Codable, CaseIterable {
    case forSale = "for_sale"
    case lostAndFound = "lost_and_found"
    case recommendations = "recommendations"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .forSale: return "Venda"
        case .lostAndFound: return "Achados e perdidos"
        case .recommendations: return "Recomendações"
        case .general: return "Geral"
        }
    }
    
    var iconName: String {
        switch self {
        case .forSale: return "tag"
        case .lostAndFound: return "magnifyingglass"
        case .recommendations: return "star"
        case .general: return "text.bubble"
        }
    }
}
