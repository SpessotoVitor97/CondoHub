//
//  HomeDeliveriesViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Home Deliveries ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol HomeDeliveriesViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var deliveries: [Delivery] { get }
    var recentDeliveries: [Delivery] { get }
    var error: AppError? { get }
    
    // MARK: - Public Methods
    func loadDeliveries() async
    func showDeliveryManagement()
}