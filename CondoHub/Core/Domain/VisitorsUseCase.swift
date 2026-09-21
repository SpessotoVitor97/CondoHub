//
//  VisitorsUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Use case for visitors business logic
/// Follows Single Responsibility Principle: handles only visitor-related business operations
protocol VisitorsUseCaseProtocol {
    func getUpcomingVisitors(from visitors: [Visitor]) -> [Visitor]
    func getActiveVisitors(from visitors: [Visitor]) -> [Visitor]
    func getVisitorStatusMessage(for visitor: Visitor) -> String
    func canAddNewVisitor(from visitors: [Visitor]) -> Bool
}

class VisitorsUseCase: VisitorsUseCaseProtocol {
    
    func getUpcomingVisitors(from visitors: [Visitor]) -> [Visitor] {
        let now = Date()
        return visitors.filter { $0.arrivalDate >= now && $0.status != .cancelled }
            .sorted { $0.arrivalDate < $1.arrivalDate }
    }
    
    func getActiveVisitors(from visitors: [Visitor]) -> [Visitor] {
        let now = Date()
        return visitors.filter { $0.arrivalDate <= now && $0.expirationDate >= now && $0.status == .active }
            .sorted { $0.arrivalDate < $1.arrivalDate }
    }
    
    func getVisitorStatusMessage(for visitor: Visitor) -> String {
        switch visitor.status {
        case .pending:
            return "Visitante pendente de aprovação"
        case .active:
            return "Visitante ativo no condomínio"
        case .completed:
            return "Visita concluída"
        case .cancelled:
            return "Visita cancelada"
        }
    }
    
    func canAddNewVisitor(from visitors: [Visitor]) -> Bool {
        let activeVisitors = getActiveVisitors(from: visitors)
        // Allow max 5 active visitors per apartment
        return activeVisitors.count < 5
    }
}