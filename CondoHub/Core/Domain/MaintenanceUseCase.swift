//
//  MaintenanceUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Use case for maintenance business logic
/// Follows Single Responsibility Principle: handles only maintenance-related business operations
protocol MaintenanceUseCaseProtocol {
    func getActiveRequests(from requests: [MaintenanceRequest]) -> [MaintenanceRequest]
    func getUrgentRequests(from requests: [MaintenanceRequest]) -> [MaintenanceRequest]
    func getMaintenanceStatusMessage(for request: MaintenanceRequest) -> String
    func canCreateNewRequest(from requests: [MaintenanceRequest]) -> Bool
}

class MaintenanceUseCase: MaintenanceUseCaseProtocol {
    
    func getActiveRequests(from requests: [MaintenanceRequest]) -> [MaintenanceRequest] {
        return requests.filter { $0.status != .completed && $0.status != .cancelled }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    func getUrgentRequests(from requests: [MaintenanceRequest]) -> [MaintenanceRequest] {
        return requests.filter { $0.priority == .high || $0.priority == .urgent }
            .filter { $0.status != .completed && $0.status != .cancelled }
    }
    
    func getMaintenanceStatusMessage(for request: MaintenanceRequest) -> String {
        switch request.status {
        case .reported:
            return "Reportado"
        case .underReview:
            return "Em análise"
        case .scheduled:
            return "Agendado"
        case .inProgress:
            return "Em andamento"
        case .completed:
            return "Concluído"
        case .cancelled:
            return "Cancelado"
        }
    }
    
    func canCreateNewRequest(from requests: [MaintenanceRequest]) -> Bool {
        let activeRequests = getActiveRequests(from: requests)
        // Allow max 3 active requests per apartment
        return activeRequests.count < 3
    }
}