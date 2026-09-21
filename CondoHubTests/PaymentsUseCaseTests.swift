//
//  PaymentsUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct PaymentsUseCaseTests {
    let useCase = PaymentsUseCase()
    
    @Test func testGetOutstandingBalance() async throws {
        // Given
        let payments = [
            Payment(
                referenceMonth: "01/2026",
                amount: 500.0,
                dueDate: Date(),
                status: .paid
            ),
            Payment(
                referenceMonth: "02/2026",
                amount: 1500.0,
                dueDate: Date(),
                status: .pending
            ),
            Payment(
                referenceMonth: "03/2026",
                amount: 200.0,
                dueDate: Date(),
                status: .overdue
            )
        ]
        
        // When
        let balance = useCase.getOutstandingBalance(from: payments)
        
        // Then
        #expect(balance == 1700.0) // 1500 + 200
    }
    
    @Test func testGetPendingPayments() async throws {
        // Given
        let payments = [
            Payment(
                referenceMonth: "01/2026",
                amount: 500.0,
                dueDate: Date(),
                status: .paid
            ),
            Payment(
                referenceMonth: "02/2026",
                amount: 1500.0,
                dueDate: Date(),
                status: .pending
            ),
            Payment(
                referenceMonth: "03/2026",
                amount: 200.0,
                dueDate: Date(),
                status: .overdue
            )
        ]
        
        // When
        let pending = useCase.getPendingPayments(from: payments)
        
        // Then
        #expect(pending.count == 1)
        #expect(pending.first?.status == .pending)
    }
    
    @Test func testGetOverduePayments() async throws {
        // Given
        let payments = [
            Payment(
                referenceMonth: "01/2026",
                amount: 500.0,
                dueDate: Date(),
                status: .paid
            ),
            Payment(
                referenceMonth: "02/2026",
                amount: 1500.0,
                dueDate: Date(),
                status: .pending
            ),
            Payment(
                referenceMonth: "03/2026",
                amount: 200.0,
                dueDate: Date(),
                status: .overdue
            )
        ]
        
        // When
        let overdue = useCase.getOverduePayments(from: payments)
        
        // Then
        #expect(overdue.count == 1)
        #expect(overdue.first?.status == .overdue)
    }
    
    @Test func testGetPaymentStatusMessage() async throws {
        // Given
        let pendingPayment = Payment(
            referenceMonth: "01/2026",
            amount: 500.0,
            dueDate: Date(),
            status: .pending
        )
        
        let paidPayment = Payment(
            referenceMonth: "02/2026",
            amount: 1500.0,
            dueDate: Date(),
            status: .paid
        )
        
        // When
        let pendingMessage = useCase.getPaymentStatusMessage(for: pendingPayment)
        let paidMessage = useCase.getPaymentStatusMessage(for: paidPayment)
        
        // Then
        #expect(pendingMessage.contains("pendente"))
        #expect(paidMessage.contains("realizado"))
    }
    
    @Test func testCanProcessPayment() async throws {
        // Given
        let pendingPayment = Payment(
            referenceMonth: "01/2026",
            amount: 500.0,
            dueDate: Date(),
            status: .pending
        )
        
        let paidPayment = Payment(
            referenceMonth: "02/2026",
            amount: 1500.0,
            dueDate: Date(),
            status: .paid
        )
        
        // When
        let canProcessPending = useCase.canProcessPayment(for: pendingPayment)
        let canProcessPaid = useCase.canProcessPayment(for: paidPayment)
        
        // Then
        #expect(canProcessPending == true)
        #expect(canProcessPaid == false)
    }
}