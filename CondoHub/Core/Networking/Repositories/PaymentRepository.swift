//
//  PaymentRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol PaymentRepositoryProtocol {
    func getPayments() async throws -> [Payment]
    func getPayment(id: UUID) async throws -> Payment
    func createPayment(_ payment: Payment) async throws -> Payment
    func processPayment(id: UUID, method: PaymentMethod) async throws -> Payment
    func getOutstandingBalance() async throws -> Double
    func getPaymentHistory() async throws -> [Payment]
}

class MockPaymentRepository: PaymentRepositoryProtocol {
    private let remoteDataSource: PaymentRemoteDataSourceProtocol
    private var localPayments: [Payment] = []
    
    init(remoteDataSource: PaymentRemoteDataSourceProtocol = PaymentRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getPayments() async throws -> [Payment] {
        // Fetch from remote and cache locally
        let remotePayments = try await remoteDataSource.fetchPayments()
        localPayments = remotePayments
        return localPayments
    }
    
    func getPayment(id: UUID) async throws -> Payment {
        guard let payment = localPayments.first(where: { $0.id == id }) else {
            throw NSError(domain: "PaymentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Payment not found"])
        }
        return payment
    }
    
    func createPayment(_ payment: Payment) async throws -> Payment {
        localPayments.append(payment)
        return payment
    }
    
    func processPayment(id: UUID, method: PaymentMethod) async throws -> Payment {
        guard let index = localPayments.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "PaymentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Payment not found"])
        }
        localPayments[index].status = .paid
        localPayments[index].paidDate = Date()
        localPayments[index].paymentMethod = method
        return localPayments[index]
    }
    
    func getOutstandingBalance() async throws -> Double {
        return localPayments.filter { $0.status == .pending || $0.status == .overdue }.reduce(0) { $0 + $1.amount }
    }
    
    func getPaymentHistory() async throws -> [Payment] {
        return localPayments.filter { $0.status == .paid }.sorted { $0.paidDate! > $1.paidDate! }
    }
}
