//
//  MaintenanceViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Maintenance ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol MaintenanceViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var requests: [MaintenanceRequest] { get }
    var selectedRequest: MaintenanceRequest? { get }
    var showingAddRequest: Bool { get }
    var showingDeleteAlert: Bool { get }
    var requestToDelete: MaintenanceRequest? { get }
    var error: AppError? { get }
    
    func loadRequests() async
    func getActiveRequests() -> [MaintenanceRequest]
    func getUrgentRequests() -> [MaintenanceRequest]
    func getMaintenanceStatusMessage(for request: MaintenanceRequest) -> String
    func addRequest(_ request: MaintenanceRequest) async
    func cancelRequest(_ request: MaintenanceRequest?) async
    func selectRequest(_ request: MaintenanceRequest)
    func clearError()
}