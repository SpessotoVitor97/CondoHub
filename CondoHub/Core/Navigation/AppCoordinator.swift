//
//  AppCoordinator.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// Protocol for navigation coordinators
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol CoordinatorProtocol: ObservableObject {
    var navigationPath: NavigationPath { get set }
}

/// Main app coordinator for navigation management
/// Follows Single Responsibility Principle: only handles navigation
class AppCoordinator: CoordinatorProtocol {
    @Published var navigationPath = NavigationPath()
    
    init() {}
    
    // MARK: - Navigation Methods
    func navigateTo(_ destination: AppDestination) {
        navigationPath.append(destination)
    }
    
    func goBack() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }
    
    func goToRoot() {
        navigationPath.removeLast(navigationPath.count)
    }
}

/// App destinations for navigation
enum AppDestination: Hashable {
    case home
    case deliveries
    case reservations
    case maintenance
    case payments
    case visitors
    case announcements
    case documents
    case community
    case settings
    case deliveryDetail(Delivery)
    case reservationDetail(Reservation)
    case maintenanceDetail(MaintenanceRequest)
    case paymentDetail(Payment)
    case visitorDetail(Visitor)
    case announcementDetail(Announcement)
}