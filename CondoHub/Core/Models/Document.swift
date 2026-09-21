//
//  Document.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class Document {
    var id: UUID
    var title: String
    var category: DocumentCategory
    var date: Date
    var fileType: String
    var fileSize: Int
    var fileUrl: String?
    
    init(id: UUID = UUID(), title: String, category: DocumentCategory, date: Date = Date(), fileType: String, fileSize: Int, fileUrl: String? = nil) {
        self.id = id
        self.title = title
        self.category = category
        self.date = date
        self.fileType = fileType
        self.fileSize = fileSize
        self.fileUrl = fileUrl
    }
}

enum DocumentCategory: String, Codable, CaseIterable {
    case rules = "rules"
    case meetingMinutes = "meeting_minutes"
    case financialReports = "financial_reports"
    case regulations = "regulations"
    case notices = "notices"
    case contracts = "contracts"
    case forms = "forms"
    
    var displayName: String {
        switch self {
        case .rules: return "Regras do condomínio"
        case .meetingMinutes: return "Atas de reunião"
        case .financialReports: return "Relatórios financeiros"
        case .regulations: return "Regulamentos"
        case .notices: return "Avisos"
        case .contracts: return "Contratos"
        case .forms: return "Formulários"
        }
    }
    
    var iconName: String {
        switch self {
        case .rules: return "book"
        case .meetingMinutes: return "doc.text"
        case .financialReports: return "chart.bar"
        case .regulations: return "gavel"
        case .notices: return "megaphone"
        case .contracts: return "signature"
        case .forms: return "doc"
        }
    }
}
