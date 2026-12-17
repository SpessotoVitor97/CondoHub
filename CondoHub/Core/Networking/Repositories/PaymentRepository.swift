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
    private let demoSessionStore: DemoSessionStore?
    private var localPayments: [Payment] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: PaymentRemoteDataSourceProtocol = PaymentRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
    }
    
    func getPayments() async throws -> [Payment] {
        if let demoSessionStore {
            return demoSessionStore.payments
        }
        if !hasLoaded {
            localPayments = try await remoteDataSource.fetchPayments()
            hasLoaded = true
        }
        return localPayments
    }
    
    func getPayment(id: UUID) async throws -> Payment {
        let payments = try await getPayments()
        guard let payment = payments.first(where: { $0.id == id }) else {
            throw NSError(domain: "PaymentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Payment not found"])
        }
        return payment
    }
    
    func createPayment(_ payment: Payment) async throws -> Payment {
        _ = try await getPayments()
        if let demoSessionStore {
            demoSessionStore.payments.insert(payment, at: 0)
        } else {
            localPayments.insert(payment, at: 0)
        }
        return payment
    }
    
    func processPayment(id: UUID, method: PaymentMethod) async throws -> Payment {
        let payments = try await getPayments()
        guard let index = payments.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "PaymentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Payment not found"])
        }
        let payment: Payment
        if let demoSessionStore {
            payment = demoSessionStore.payments[index]
        } else {
            payment = localPayments[index]
        }
        payment.status = .paid
        payment.paidDate = Date()
        payment.paymentMethod = method
        return payment
    }
    
    func getOutstandingBalance() async throws -> Double {
        let payments = try await getPayments()
        return payments.filter { $0.status == .pending || $0.status == .overdue }.reduce(0) { $0 + $1.amount }
    }
    
    func getPaymentHistory() async throws -> [Payment] {
        let payments = try await getPayments()
        return payments.filter { $0.status == .paid }
            .sorted { ($0.paidDate ?? .distantPast) > ($1.paidDate ?? .distantPast) }
    }
}
