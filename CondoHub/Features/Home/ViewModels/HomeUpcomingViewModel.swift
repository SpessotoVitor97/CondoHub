//
//  HomeUpcomingViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for home upcoming section (visitors, reservations, maintenance)
/// Follows Single Responsibility Principle: only handles upcoming-related state and logic
@MainActor
class HomeUpcomingViewModel: HomeUpcomingViewModelProtocol {
    // MARK: - Published Properties
    @Published var visitors: [Visitor] = []
    @Published var reservations: [Reservation] = []
    @Published var maintenanceRequests: [MaintenanceRequest] = []
    @Published var upcomingItems: [UpcomingItem] = []
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let visitorRepository: VisitorRepositoryProtocol
    private let reservationRepository: ReservationRepositoryProtocol
    private let maintenanceRepository: MaintenanceRepositoryProtocol
    private let homeUseCase: HomeUseCaseProtocol
    
    // MARK: - Initialization
    init(
        visitorRepository: VisitorRepositoryProtocol,
        reservationRepository: ReservationRepositoryProtocol,
        maintenanceRepository: MaintenanceRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol
    ) {
        self.visitorRepository = visitorRepository
        self.reservationRepository = reservationRepository
        self.maintenanceRepository = maintenanceRepository
        self.homeUseCase = homeUseCase
    }
    
    // MARK: - Public Methods
    func loadUpcomingData() async {
        do {
            async let visitorsTask = visitorRepository.getUpcomingVisitors()
            async let reservationsTask = reservationRepository.getUpcomingReservations()
            async let maintenanceTask = maintenanceRepository.getActiveRequests()
            
            let visitors = try await visitorsTask
            let reservations = try await reservationsTask
            let maintenanceRequests = try await maintenanceTask
            
            self.visitors = visitors
            self.reservations = reservations
            self.maintenanceRequests = maintenanceRequests
            
            upcomingItems = homeUseCase.getUpcomingItems(
                from: visitors,
                reservations: reservations,
                maintenanceRequests: maintenanceRequests
            )
            
            error = nil
        } catch {
            self.error = .dataError("Não foi possível carregar os próximos eventos")
        }
    }
    
    func showVisitorRegistration() {
        // TODO: Navigate to visitor registration screen
    }
    
    func showReservationCreation() {
        // TODO: Navigate to reservation creation screen
    }
    
    func showMaintenanceRequest() {
        // TODO: Navigate to maintenance request screen
    }
}