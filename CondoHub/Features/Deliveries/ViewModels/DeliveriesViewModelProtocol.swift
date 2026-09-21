//
//  DeliveriesViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Deliveries ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol DeliveriesViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var deliveries: [Delivery] { get }
    var selectedDelivery: Delivery? { get }
    var error: AppError? { get }
    
    func loadDeliveries() async
    func getActiveDeliveries() -> [Delivery]
    func getDeliveriesByDate(_ date: Date) -> [Delivery]
    func markAsPickedUp(_ delivery: Delivery) async
    func selectDelivery(_ delivery: Delivery)
    func clearError()
}
