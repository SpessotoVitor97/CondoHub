//
//  DeliveriesViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for deliveries screen
/// Follows Single Responsibility Principle: only handles delivery-related state and logic
@MainActor
class DeliveriesViewModel: DeliveriesViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var deliveries: [Delivery] = []
    @Published var selectedDelivery: Delivery?
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let deliveryRepository: DeliveryRepositoryProtocol
    private let deliveriesUseCase: DeliveriesUseCaseProtocol
    
    // MARK: - Initialization
    init(
        deliveryRepository: DeliveryRepositoryProtocol,
        deliveriesUseCase: DeliveriesUseCaseProtocol
    ) {
        self.deliveryRepository = deliveryRepository
        self.deliveriesUseCase = deliveriesUseCase
    }
    
    // MARK: - Public Methods
    func loadDeliveries() async {
        isLoading = true
        error = nil
        
        do {
            deliveries = try await deliveryRepository.getDeliveries()
        } catch {
            self.error = .dataError("Não foi possível carregar as encomendas")
        }
        
        isLoading = false
    }
    
    func getActiveDeliveries() -> [Delivery] {
        return deliveriesUseCase.getPendingDeliveries(from: deliveries)
    }
    
    func getDeliveriesByDate(_ date: Date) -> [Delivery] {
        return deliveriesUseCase.getDeliveriesByDate(from: deliveries, date: date)
    }
    
    func markAsPickedUp(_ delivery: Delivery) async {
        do {
            _ = try await deliveryRepository.markAsPickedUp(id: delivery.id)
            await loadDeliveries()
        } catch {
            self.error = .dataError("Não foi possível marcar como retirado")
        }
    }
    
    func selectDelivery(_ delivery: Delivery) {
        selectedDelivery = delivery
    }
    
    func clearError() {
        error = nil
    }
}