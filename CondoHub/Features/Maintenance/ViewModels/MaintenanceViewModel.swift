//
//  MaintenanceViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for maintenance screen
/// Follows Single Responsibility Principle: only handles maintenance-related state and logic
@MainActor
class MaintenanceViewModel: MaintenanceViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var requests: [MaintenanceRequest] = []
    @Published var selectedRequest: MaintenanceRequest?
    @Published var showingAddRequest = false
    @Published var showingDeleteAlert = false
    @Published var requestToDelete: MaintenanceRequest?
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let maintenanceRepository: MaintenanceRepositoryProtocol
    private let maintenanceUseCase: MaintenanceUseCaseProtocol
    
    // MARK: - Initialization
    init(
        maintenanceRepository: MaintenanceRepositoryProtocol,
        maintenanceUseCase: MaintenanceUseCaseProtocol
    ) {
        self.maintenanceRepository = maintenanceRepository
        self.maintenanceUseCase = maintenanceUseCase
    }
    
    // MARK: - Public Methods
    func loadRequests() async {
        isLoading = true
        error = nil
        
        do {
            requests = try await maintenanceRepository.getMaintenanceRequests()
        } catch {
            self.error = .dataError("Não foi possível carregar as solicitações")
        }
        
        isLoading = false
    }
    
    func getActiveRequests() -> [MaintenanceRequest] {
        return maintenanceUseCase.getActiveRequests(from: requests)
    }
    
    func getUrgentRequests() -> [MaintenanceRequest] {
        return maintenanceUseCase.getUrgentRequests(from: requests)
    }
    
    func getMaintenanceStatusMessage(for request: MaintenanceRequest) -> String {
        return maintenanceUseCase.getMaintenanceStatusMessage(for: request)
    }
    
    func addRequest(_ request: MaintenanceRequest) async {
        do {
            let added = try await maintenanceRepository.createMaintenanceRequest(request)
            requests.append(added)
        } catch {
            self.error = .dataError("Não foi possível criar a solicitação")
        }
    }
    
    func cancelRequest(_ request: MaintenanceRequest?) async {
        guard let request = request else { return }
        do {
            try await maintenanceRepository.cancelMaintenanceRequest(id: request.id)
            await loadRequests()
        } catch {
            self.error = .dataError("Não foi possível cancelar a solicitação")
        }
    }
    
    func selectRequest(_ request: MaintenanceRequest) {
        selectedRequest = request
    }
    
    func clearError() {
        error = nil
    }
}