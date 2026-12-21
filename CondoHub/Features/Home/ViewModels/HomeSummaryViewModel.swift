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
    private let authService: AuthService
    private let apartmentRepository: ApartmentRepositoryProtocol?
    
    // MARK: - Initialization
    init(
        paymentRepository: PaymentRepositoryProtocol,
        maintenanceRepository: MaintenanceRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol,
        authService: AuthService,
        apartmentRepository: ApartmentRepositoryProtocol? = nil
    ) {
        self.paymentRepository = paymentRepository
        self.maintenanceRepository = maintenanceRepository
        self.homeUseCase = homeUseCase
        self.authService = authService
        self.apartmentRepository = apartmentRepository
        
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
            updateGreeting()

            if let user = authService.currentUser, let apartmentRepository {
                userApartment = try? await apartmentRepository.getApartmentByUser(userId: user.id)
            } else {
                userApartment = nil
            }
            
            error = nil
        } catch {
            self.error = .dataError("Não foi possível carregar os dados do resumo")
        }
    }
    
    func updateGreeting() {
        greetingText = homeUseCase.getGreeting(for: authService.currentUser)
    }

    func clearData() {
        userApartment = nil
        outstandingBalance = 0
        activeMaintenanceCount = 0
        greetingText = "Olá"
        error = nil
    }
}