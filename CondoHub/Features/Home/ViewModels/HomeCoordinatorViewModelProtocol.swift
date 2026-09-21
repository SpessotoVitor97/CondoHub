//
//  HomeCoordinatorViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Home Coordinator ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol HomeCoordinatorViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var isLoading: Bool { get }
    var unreadNotificationCount: Int { get }
    var selectedAnnouncement: Announcement? { get }
    var error: AppError? { get }
    
    // MARK: - Sheet States
    var showVisitorSheet: Bool { get }
    var showReservationSheet: Bool { get }
    var showMaintenanceSheet: Bool { get }
    var showDeliverySheet: Bool { get }
    var showPaymentSheet: Bool { get }
    var showConciergeSheet: Bool { get }
    var showNotificationSheet: Bool { get }
    
    // MARK: - Public Methods
    func loadAllData() async
    func showVisitorRegistration()
    func showReservationCreation()
    func showMaintenanceRequest()
    func showDeliveryManagement()
    func showPaymentManagement()
    func showConcierge()
    func showNotifications()
    func selectAnnouncement(_ announcement: Announcement)
    func clearError()
}