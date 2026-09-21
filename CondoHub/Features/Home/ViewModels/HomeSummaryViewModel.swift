//
//  HomeSummaryViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for home summary section (header and apartment summary)
/// Follows Single Responsibility Principle: only handles summary-related state and logic
@MainActor
class HomeSummaryViewModel: HomeSummaryViewModelProtocol {
    // MARK: - Published Properties
    @Published var userApartment: Apartment?
    @Published var outstandingBalance: Double = 0
    @Published var activeMaintenanceCount: Int = 0
    @Published var greetingText: String = "Olá"
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let paymentRepository: PaymentRepositoryProtocol
    private let maintenanceRepository: MaintenanceRepositoryProtocol
    private let homeUseCase: HomeUseCaseProtocol
    private let authService: MockAuthService
    
    // MARK: - Initialization
    init(
        paymentRepository: PaymentRepositoryProtocol,
        maintenanceRepository: MaintenanceRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol,
        authService: MockAuthService
    ) {
        self.paymentRepository = paymentRepository
        self.maintenanceRepository = maintenanceRepository
        self.homeUseCase = homeUseCase
        self.authService = authService
        
        updateGreeting()
    }
    
    // MARK: - Public Methods
    func loadSummaryData() async {
        do {
            async let paymentsTask = paymentRepository.getPayments()
            async let maintenanceTask = maintenanceRepository.getActiveRequests()
            
            let payments = try await paymentsTask
            let maintenanceRequests = try await maintenanceTask
            
            outstandingBalance = homeUseCase.getOutstandingBalance(from: payments)
            activeMaintenanceCount = homeUseCase.getActiveMaintenanceCount(from: maintenanceRequests)
            
            // TODO: Load apartment data through repository
            userApartment = nil
            
            error = nil
        } catch {
            self.error = .dataError("Não foi possível carregar os dados do resumo")
        }
    }
    
    func updateGreeting() {
        greetingText = homeUseCase.getGreeting(for: authService.currentUser)
    }
    
    func navigateToProfile() {
        // TODO: Implement profile navigation
    }
}