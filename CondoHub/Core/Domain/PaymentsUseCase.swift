//
//  PaymentsUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Use case for payments business logic
/// Follows Single Responsibility Principle: handles only payment-related business operations
protocol PaymentsUseCaseProtocol {
    func getOutstandingBalance(from payments: [Payment]) -> Double
    func getPendingPayments(from payments: [Payment]) -> [Payment]
    func getOverduePayments(from payments: [Payment]) -> [Payment]
    func getPaymentStatusMessage(for payment: Payment) -> String
    func canProcessPayment(for payment: Payment) -> Bool
}

class PaymentsUseCase: PaymentsUseCaseProtocol {
    
    func getOutstandingBalance(from payments: [Payment]) -> Double {
        return payments.filter { $0.status == .pending || $0.status == .overdue }
            .reduce(0) { $0 + $1.amount }
    }
    
    func getPendingPayments(from payments: [Payment]) -> [Payment] {
        return payments.filter { $0.status == .pending }
            .sorted { $0.dueDate < $1.dueDate }
    }
    
    func getOverduePayments(from payments: [Payment]) -> [Payment] {
        return payments.filter { $0.status == .overdue }
            .sorted { $0.dueDate < $1.dueDate }
    }
    
    func getPaymentStatusMessage(for payment: Payment) -> String {
        switch payment.status {
        case .pending:
            return "Pagamento pendente"
        case .paid:
            return "Pagamento realizado"
        case .overdue:
            return "Pagamento atrasado"
        case .cancelled:
            return "Pagamento cancelado"
        }
    }
    
    func canProcessPayment(for payment: Payment) -> Bool {
        return payment.status == .pending || payment.status == .overdue
    }
}