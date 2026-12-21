//
//  PaymentsViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Payments ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol PaymentsViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var payments: [Payment] { get }
    var selectedPayment: Payment? { get }
    var showingPaymentSheet: Bool { get }
    var paymentToProcess: Payment? { get }
    var error: AppError? { get }
    
    func loadPayments() async
    func getOutstandingBalance() -> Double
    func getPendingCount() -> Int
    func getOverdueCount() -> Int
    func getPendingPayments() -> [Payment]
    func getOverduePayments() -> [Payment]
    func processPayment(_ payment: Payment, method: PaymentMethod) async -> Bool
    func selectPayment(_ payment: Payment)
    func selectPaymentForProcessing(_ payment: Payment)
    func clearError()
}