//
//  HomeDeliveriesViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for home deliveries section
/// Follows Single Responsibility Principle: only handles delivery-related state and logic
@MainActor
class HomeDeliveriesViewModel: HomeDeliveriesViewModelProtocol {
    // MARK: - Published Properties
    @Published var deliveries: [Delivery] = []
    @Published var recentDeliveries: [Delivery] = []
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let deliveryRepository: DeliveryRepositoryProtocol
    private let homeUseCase: HomeUseCaseProtocol
    
    // MARK: - Initialization
    init(
        deliveryRepository: DeliveryRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol
    ) {
        self.deliveryRepository = deliveryRepository
        self.homeUseCase = homeUseCase
    }
    
    // MARK: - Public Methods
    func loadDeliveries() async {
        do {
            deliveries = try await deliveryRepository.getDeliveries()
            recentDeliveries = homeUseCase.getRecentDeliveries(from: deliveries)
            error = nil
        } catch {
            self.error = .dataError("Não foi possível carregar as encomendas")
        }
    }

    func clearData() {
        deliveries = []
        recentDeliveries = []
        error = nil
    }
}