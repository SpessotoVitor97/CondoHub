//
//  HomeSummaryViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Home Summary ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol HomeSummaryViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var userApartment: Apartment? { get }
    var outstandingBalance: Double { get }
    var activeMaintenanceCount: Int { get }
    var greetingText: String { get }
    var error: AppError? { get }
    
    // MARK: - Public Methods
    func loadSummaryData() async
    func updateGreeting()
    func navigateToProfile()
}