import Foundation
import Testing
@testable import CondoHub

@MainActor
struct PaymentsViewModelTests {
    private final class FailingPaymentRepository: PaymentRepositoryProtocol {
        struct Failure: Error {}

        private let payments: [Payment]

        init(payments: [Payment]) {
            self.payments = payments
        }

        func getPayments() async throws -> [Payment] { payments }
        func getPayment(id: UUID) async throws -> Payment { throw Failure() }
        func createPayment(_ payment: Payment) async throws -> Payment { throw Failure() }
        func processPayment(id: UUID, method: PaymentMethod) async throws -> Payment { throw Failure() }
        func getOutstandingBalance() async throws -> Double { 0 }
        func getPaymentHistory() async throws -> [Payment] { [] }
    }

    @Test func rejectedPaymentReportsFailureAndStaysPending() async throws {
        let payment = Payment(referenceMonth: "06/2027", amount: 850, dueDate: Date(), status: .pending)
        let viewModel = PaymentsViewModel(
            paymentRepository: FailingPaymentRepository(payments: [payment]),
            paymentsUseCase: PaymentsUseCase()
        )
        await viewModel.loadPayments()

        let succeeded = await viewModel.processPayment(payment, method: .pix)

        #expect(succeeded == false)
        #expect(viewModel.payments.map(\.status) == [.pending])
        #expect(viewModel.error == nil)
    }

    @Test func acceptedPaymentReportsSuccessAndBecomesPaid() async throws {
        let viewModel = PaymentsViewModel(
            paymentRepository: MockPaymentRepository(demoSessionStore: DemoSessionStore()),
            paymentsUseCase: PaymentsUseCase()
        )
        await viewModel.loadPayments()
        let payment = try #require(viewModel.payments.first { $0.status == .pending })

        let succeeded = await viewModel.processPayment(payment, method: .pix)

        #expect(succeeded)
        #expect(viewModel.payments.first { $0.id == payment.id }?.status == .paid)
    }
}
