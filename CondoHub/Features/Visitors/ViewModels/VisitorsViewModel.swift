//
//  VisitorsViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for visitors screen
/// Follows Single Responsibility Principle: only handles visitor-related state and logic
@MainActor
class VisitorsViewModel: VisitorsViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var visitors: [Visitor] = []
    @Published var showingAddVisitor = false
    @Published var selectedVisitor: Visitor?
    @Published var showingDeleteAlert = false
    @Published var visitorToDelete: Visitor?
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let visitorRepository: VisitorRepositoryProtocol
    private let visitorsUseCase: VisitorsUseCaseProtocol
    
    // MARK: - Initialization
    init(
        visitorRepository: VisitorRepositoryProtocol,
        visitorsUseCase: VisitorsUseCaseProtocol
    ) {
        self.visitorRepository = visitorRepository
        self.visitorsUseCase = visitorsUseCase
    }
    
    // MARK: - Public Methods
    func loadVisitors() async {
        isLoading = true
        error = nil
        
        do {
            visitors = try await visitorRepository.getVisitors()
        } catch {
            self.error = .dataError("Não foi possível carregar os visitantes")
        }
        
        isLoading = false
    }
    
    func getUpcomingVisitors() -> [Visitor] {
        return visitorsUseCase.getUpcomingVisitors(from: visitors)
    }
    
    func getActiveVisitors() -> [Visitor] {
        return visitorsUseCase.getActiveVisitors(from: visitors)
    }
    
    func canAddNewVisitor() -> Bool {
        return visitorsUseCase.canAddNewVisitor(from: visitors)
    }
    
    func addVisitor(_ visitor: Visitor) async -> Visitor? {
        do {
            let added = try await visitorRepository.createVisitor(visitor)
            visitors.insert(added, at: 0)
            return added
        } catch {
            self.error = .dataError("Não foi possível adicionar o visitante")
            return nil
        }
    }
    
    func cancelVisitor(_ visitor: Visitor?) async {
        guard let visitor = visitor else { return }
        do {
            try await visitorRepository.cancelVisitor(id: visitor.id)
            await loadVisitors()
        } catch {
            self.error = .dataError("Não foi possível cancelar o visitante")
        }
    }
    
    func selectVisitor(_ visitor: Visitor) {
        selectedVisitor = visitor
    }
    
    func clearError() {
        error = nil
    }
}