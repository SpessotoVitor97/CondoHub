//
//  VisitorsViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Visitors ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol VisitorsViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var visitors: [Visitor] { get }
    var showingAddVisitor: Bool { get }
    var selectedVisitor: Visitor? { get }
    var showingDeleteAlert: Bool { get }
    var visitorToDelete: Visitor? { get }
    var error: AppError? { get }
    
    func loadVisitors() async
    func getUpcomingVisitors() -> [Visitor]
    func getActiveVisitors() -> [Visitor]
    func canAddNewVisitor() -> Bool
    func addVisitor(_ visitor: Visitor) async -> Visitor?
    func cancelVisitor(_ visitor: Visitor?) async
    func selectVisitor(_ visitor: Visitor)
    func clearError()
}