//
//  HomeUpcomingViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Home Upcoming ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol HomeUpcomingViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var visitors: [Visitor] { get }
    var reservations: [Reservation] { get }
    var maintenanceRequests: [MaintenanceRequest] { get }
    var upcomingItems: [UpcomingItem] { get }
    var error: AppError? { get }
    
    // MARK: - Public Methods
    func loadUpcomingData() async
    func showVisitorRegistration()
    func showReservationCreation()
    func showMaintenanceRequest()
}