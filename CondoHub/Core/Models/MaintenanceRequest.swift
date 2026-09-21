//
//  MaintenanceRequest.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct MaintenanceRequestDTO: Codable {
    let id: UUID
    let title: String
    let description: String
    let category: String
    let priority: String
    let status: String
    let requestDate: String
    let scheduledDate: String?
    let completedDate: String?
    let requesterName: String
    let unitNumber: String
    let photos: [String]
    let notes: String?
    
    func toModel() -> MaintenanceRequest {
        let dateFormatter = ISO8601DateFormatter()
        let requestDate = dateFormatter.date(from: self.requestDate) ?? Date()
        let scheduledDate = self.scheduledDate != nil ? dateFormatter.date(from: self.scheduledDate!) : nil
        let completedDate = self.completedDate != nil ? dateFormatter.date(from: self.completedDate!) : nil
        
        // Map category
        let maintenanceCategory: MaintenanceCategory
        switch category.lowercased() {
        case "plumbing":
            maintenanceCategory = .plumbing
        case "electrical":
            maintenanceCategory = .electrical
        case "carpentry":
            maintenanceCategory = .commonArea
        case "locksmith":
            maintenanceCategory = .security
        default:
            maintenanceCategory = .electrical
        }
        
        // Map priority
        let maintenancePriority: MaintenancePriority
        switch priority.lowercased() {
        case "low":
            maintenancePriority = .low
        case "medium":
            maintenancePriority = .medium
        case "high":
            maintenancePriority = .high
        case "urgent":
            maintenancePriority = .urgent
        default:
            maintenancePriority = .medium
        }
        
        // Map status
        let maintenanceStatus: MaintenanceStatus
        switch status.lowercased() {
        case "pending":
            maintenanceStatus = .reported
        case "in_progress":
            maintenanceStatus = .inProgress
        case "completed":
            maintenanceStatus = .completed
        default:
            maintenanceStatus = .reported
        }
        
        return MaintenanceRequest(
            id: id,
            category: maintenanceCategory,
            title: title,
            requestDescription: description,
            priority: maintenancePriority,
            createdAt: requestDate,
            scheduledAt: scheduledDate,
            status: maintenanceStatus,
            photos: photos,
            staffComment: notes
        )
    }
}

@Model
final class MaintenanceRequest {
    var id: UUID
    var category: MaintenanceCategory
    var title: String
    var requestDescription: String
    var priority: MaintenancePriority
    var createdAt: Date
    var scheduledAt: Date?
    var status: MaintenanceStatus
    var photos: [String]
    var staffComment: String?
    
    init(id: UUID = UUID(), category: MaintenanceCategory, title: String, requestDescription: String, priority: MaintenancePriority = .medium, createdAt: Date = Date(), scheduledAt: Date? = nil, status: MaintenanceStatus = .reported, photos: [String] = [], staffComment: String? = nil) {
        self.id = id
        self.category = category
        self.title = title
        self.requestDescription = requestDescription
        self.priority = priority
        self.createdAt = createdAt
        self.scheduledAt = scheduledAt
        self.status = status
        self.photos = photos
        self.staffComment = staffComment
    }
}

enum MaintenanceCategory: String, Codable, CaseIterable {
    case plumbing = "plumbing"
    case electrical = "electrical"
    case airConditioning = "air_conditioning"
    case elevator = "elevator"
    case commonArea = "common_area"
    case security = "security"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .plumbing: return "Hidráulica"
        case .electrical: return "Elétrica"
        case .airConditioning: return "Ar condicionado"
        case .elevator: return "Elevador"
        case .commonArea: return "Área comum"
        case .security: return "Segurança"
        case .other: return "Outro"
        }
    }
    
    var iconName: String {
        switch self {
        case .plumbing: return "wrench.and.screwdriver"
        case .electrical: return "bolt"
        case .airConditioning: return "snowflake"
        case .elevator: return "arrow.up.and.down.square"
        case .commonArea: return "person.3"
        case .security: return "shield"
        case .other: return "questionmark"
        }
    }
}

enum MaintenancePriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case urgent = "urgent"
    
    var displayName: String {
        switch self {
        case .low: return "Baixa"
        case .medium: return "Média"
        case .high: return "Alta"
        case .urgent: return "Urgente"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "orange"
        case .high: return "red"
        case .urgent: return "purple"
        }
    }
}

enum MaintenanceStatus: String, Codable, CaseIterable {
    case reported = "reported"
    case underReview = "under_review"
    case scheduled = "scheduled"
    case inProgress = "in_progress"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .reported: return "Reportado"
        case .underReview: return "Em análise"
        case .scheduled: return "Agendado"
        case .inProgress: return "Em andamento"
        case .completed: return "Concluído"
        case .cancelled: return "Cancelado"
        }
    }
}
