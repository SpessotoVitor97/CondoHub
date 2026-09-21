//
//  PaymentsViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for payments screen
/// Follows Single Responsibility Principle: only handles payment-related state and logic
@MainActor
class PaymentsViewModel: PaymentsViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var payments: [Payment] = []
    @Published var selectedPayment: Payment?
    @Published var showingPaymentSheet = false
    @Published var paymentToProcess: Payment?
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let paymentRepository: PaymentRepositoryProtocol
    private let paymentsUseCase: PaymentsUseCaseProtocol
    
    // MARK: - Initialization
    init(
        paymentRepository: PaymentRepositoryProtocol,
        paymentsUseCase: PaymentsUseCaseProtocol
    ) {
        self.paymentRepository = paymentRepository
        self.paymentsUseCase = paymentsUseCase
    }
    
    // MARK: - Public Methods
    func loadPayments() async {
        isLoading = true
        error = nil
        
        do {
            payments = try await paymentRepository.getPayments()
        } catch {
            self.error = .dataError("Não foi possível carregar os pagamentos")
        }
        
        isLoading = false
    }
    
    func getOutstandingBalance() -> Double {
        return paymentsUseCase.getOutstandingBalance(from: payments)
    }
    
    func getPendingCount() -> Int {
        return paymentsUseCase.getPendingPayments(from: payments).count
    }
    
    func getOverdueCount() -> Int {
        return paymentsUseCase.getOverduePayments(from: payments).count
    }
    
    func getPendingPayments() -> [Payment] {
        return paymentsUseCase.getPendingPayments(from: payments)
    }
    
    func getOverduePayments() -> [Payment] {
        return paymentsUseCase.getOverduePayments(from: payments)
    }
    
    func processPayment(_ payment: Payment, method: PaymentMethod) async {
        do {
            _ = try await paymentRepository.processPayment(id: payment.id, method: method)
            await loadPayments()
        } catch {
            self.error = .dataError("Não foi possível processar o pagamento")
        }
    }
    
    func selectPayment(_ payment: Payment) {
        selectedPayment = payment
    }
    
    func selectPaymentForProcessing(_ payment: Payment) {
        paymentToProcess = payment
        showingPaymentSheet = true
    }
    
    func clearError() {
        error = nil
    }
}